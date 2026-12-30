<?php
/**
 * Traductions du cœur, des extensions installées et du thème actif, dans une seule langue :
 * installe celles qui manquent, met à jour les autres. Chaque élément est traité séparément :
 * un échec n'empêche pas les suivants.
 *
 * Usage : wp eval-file scripts/php/translations.php <apply|dry-run|check> <langue> <config/plugins.json>
 *   apply    installe et met à jour
 *   dry-run  affiche ce qui serait fait
 *   check    comme dry-run, mais code 2 s'il y a quelque chose à faire
 * Sortie : une ligne « niveau<TAB>message » par constat (ok|info|warn|changed), mise en forme par
 * sync_translations (lib.sh). Code : 0 rien à signaler, 1 échec réel, 2 à faire (check seulement).
 *
 * Pourquoi pas `wp language … update` : pas de filtre de langue, et --dry-run plante sur les
 * traductions qui ne viennent pas de WordPress.org (Elementor Pro).
 */

if ( ! defined( 'WP_CLI' ) || ! WP_CLI ) {
	fwrite( STDERR, "Ce script doit être lancé via `wp eval-file`.\n" );
	exit( 1 );
}

$mode   = $args[0] ?? '';
$locale = $args[1] ?? '';
$lock   = json_decode( (string) @file_get_contents( $args[2] ?? '' ), true );
if ( ! in_array( $mode, array( 'apply', 'dry-run', 'check' ), true ) || ! preg_match( '/^[a-z]{2,3}(_[A-Za-z0-9]+)*$/', $locale ) || ! isset( $lock['plugins'] ) ) {
	WP_CLI::error( 'Usage : translations.php <apply|dry-run|check> <langue> <config/plugins.json>' );
}

require_once ABSPATH . 'wp-admin/includes/plugin.php';
require_once ABSPATH . 'wp-admin/includes/update.php';
require_once ABSPATH . 'wp-admin/includes/file.php';
require_once ABSPATH . 'wp-admin/includes/misc.php';
require_once ABSPATH . 'wp-admin/includes/translation-install.php';
require_once ABSPATH . 'wp-admin/includes/class-wp-upgrader.php';

// Les URL de téléchargement d'Elementor Pro contiennent un jeton de licence : jamais affichées.
$say = static function ( $level, $message ) {
	$message = preg_replace( '#https?://\S+#', '[URL masquée]', wp_strip_all_tags( $message ) );
	echo $level, "\t", trim( preg_replace( '/\s+/', ' ', $message ) ), "\n";
};

if ( 'en_US' === $locale ) {
	$say( 'ok', 'Traductions : en_US est la langue d’origine, rien à installer' );
	WP_CLI::halt( 0 );
}

// --- Éléments à traduire ---------------------------------------------------------
$items = array(
	array( 'type' => 'core', 'slug' => 'default', 'name' => 'WordPress', 'version' => get_bloginfo( 'version' ) ),
);
foreach ( get_plugins() as $file => $data ) {
	$items[] = array(
		'type'    => 'plugin',
		'slug'    => '.' === dirname( $file ) ? basename( $file, '.php' ) : dirname( $file ),
		'name'    => $data['Name'],
		'version' => $data['Version'],
		'file'    => $file,
	);
}
foreach ( array_unique( array( get_template(), get_stylesheet() ) ) as $slug ) {
	$theme   = wp_get_theme( $slug );
	$items[] = array( 'type' => 'theme', 'slug' => $slug, 'name' => $theme->get( 'Name' ), 'version' => $theme->get( 'Version' ) );
}

// --- Vérification fraîche, dans la langue voulue ----------------------------------
// WordPress ne signale pas un échec réseau : on note quelles API ont réellement répondu.
$answered = array();
add_action(
	'http_api_debug',
	static function ( $response, $context, $class, $request, $url ) use ( &$answered ) {
		if ( 200 === wp_remote_retrieve_response_code( $response )
			&& preg_match( '#^https?://api\.wordpress\.org/(core|plugins|themes)/#', $url, $m ) ) {
			$answered[ $m[1] ] = true;
		}
	},
	10,
	5
);
$only_locale = static function () use ( $locale ) {
	return array( $locale );
};
add_filter( 'plugins_update_check_locales', $only_locale );
add_filter( 'themes_update_check_locales', $only_locale );
wp_clean_update_cache();
wp_version_check( array(), true );
wp_update_plugins();
wp_update_themes();

// Extensions à licence : leur traduction vient du fournisseur. S'il n'a pas répondu (réseau, licence
// inactive), WordPress ne connaît pas l'extension : on ne peut conclure ni « à jour » ni « sans traduction ».
$licensed      = array_column( wp_list_filter( $lock['plugins'], array( 'update_check' => 'license' ) ), 'slug' );
$vendor_silent = static function ( $item ) use ( $licensed ) {
	$updates = get_site_transient( 'update_plugins' );
	return 'plugin' === $item['type'] && in_array( $item['slug'], $licensed, true )
		&& ! isset( $updates->response[ $item['file'] ] ) && ! isset( $updates->no_update[ $item['file'] ] );
};

// Elementor Pro refuse deux appels rapprochés à son API (verrou anti-rafale) : nos scripts s'enchaînent,
// d'où un second essai sans le verrou avant de conclure à une panne.
if ( array_filter( $items, $vendor_silent ) && defined( '\\ElementorPro\\License\\API::REQUEST_LOCK_OPTION_NAME' ) ) {
	delete_option( constant( '\\ElementorPro\\License\\API::REQUEST_LOCK_OPTION_NAME' ) );
	set_site_transient( 'update_plugins', get_site_transient( 'update_plugins' ) ); // Relance l'updater d'Elementor Pro.
}

$failures = 0;
$groups   = array(
	'core'    => 'du cœur',
	'plugins' => 'des extensions',
	'themes'  => 'du thème',
);
$pending  = array();
foreach ( $groups as $group => $label ) {
	if ( empty( $answered[ $group ] ) ) {
		$failures++;
		$say( 'warn', "Traductions {$label} : WordPress.org n’a pas répondu, mises à jour non vérifiées" );
	}
	$transient = get_site_transient( "update_{$group}" );
	foreach ( (array) ( $transient->translations ?? array() ) as $offer ) {
		$offer = (object) $offer;
		if ( $locale === ( $offer->language ?? '' ) && ! empty( $offer->package ) ) {
			$pending[ $offer->type . ':' . $offer->slug ] = $offer;
		}
	}
}

// --- État et action, élément par élément -------------------------------------------
$lang_file = static function ( $item ) use ( $locale ) {
	$dirs = array( 'core' => '', 'plugin' => '/plugins', 'theme' => '/themes' );
	$base = WP_LANG_DIR . $dirs[ $item['type'] ] . '/' . ( 'core' === $item['type'] ? '' : $item['slug'] . '-' ) . $locale;
	clearstatcache();
	return file_exists( $base . '.mo' ) || file_exists( $base . '.l10n.php' );
};

$todo        = 0;
$changed     = 0;
$up_to_date  = 0;
$unavailable = array();
$unverified  = array();
foreach ( $items as $item ) {
	$label     = $item['name'] . ' ' . $item['version'];
	$installed = $lang_file( $item );
	$offer     = $pending[ $item['type'] . ':' . $item['slug'] ] ?? null;

	if ( ! $offer && $vendor_silent( $item ) ) {
		$failures++;
		$say( 'warn', "Traduction {$locale} de {$label} : non vérifiée, le fournisseur n’a pas répondu (réseau, ou licence inactive ?)" );
		continue;
	}

	if ( ! $offer && $installed ) {
		$up_to_date++;
		continue;
	}

	if ( ! $offer ) {
		$request = array( 'version' => $item['version'] );
		if ( 'core' !== $item['type'] ) {
			$request['slug'] = $item['slug'];
		}
		$response = translations_api( 'core' === $item['type'] ? 'core' : $item['type'] . 's', $request );
		if ( is_wp_error( $response ) ) {
			$failures++;
			$unverified[] = $item['name'];
			continue;
		}
		foreach ( $response['translations'] ?? array() as $candidate ) {
			if ( $locale === $candidate['language'] ) {
				$offer       = (object) $candidate;
				$offer->type = $item['type'];
				$offer->slug = $item['slug'];
				break;
			}
		}
		if ( ! $offer ) {
			$unavailable[] = $item['name'];
			continue;
		}
	}

	$todo++;
	if ( 'apply' !== $mode ) {
		$say( 'info', "Traduction {$locale} de {$label} : " . ( $installed ? 'mise à jour disponible' : 'à installer' ) );
		continue;
	}

	$skin     = new Automatic_Upgrader_Skin();
	$upgrader = new Language_Pack_Upgrader( $skin );
	$results  = $upgrader->bulk_upgrade( array( $offer ), array( 'clear_update_cache' => false ) );
	$result   = is_array( $results ) ? reset( $results ) : $results;
	if ( is_array( $result ) && $lang_file( $item ) ) {
		$changed++;
		$say( 'ok', "Traduction {$locale} de {$label} : " . ( $installed ? 'mise à jour' : 'installée' ) );
	} else {
		$failures++;
		$messages = $skin->get_upgrade_messages(); // Le dernier message de WordPress donne la raison.
		$reason   = is_wp_error( $result ) ? $result->get_error_message() : ( end( $messages ) ?: 'fichiers non installés' );
		$say( 'warn', "Traduction {$locale} de {$label} : échec ({$reason})" );
	}
}

// --- Bilan -------------------------------------------------------------------------
if ( $unverified ) {
	$say( 'warn', "Traductions {$locale} non vérifiées, WordPress.org injoignable : " . implode( ', ', $unverified ) );
}
if ( $unavailable ) {
	$say( 'info', "Sans traduction {$locale} : " . implode( ', ', $unavailable ) );
}
if ( $changed ) {
	wp_clean_update_cache(); // Sinon wp-admin annoncerait encore les traductions qu'on vient d'installer.
	$say( 'changed', (string) $changed );
}
if ( ! $failures && ( 'apply' === $mode || ! $todo ) ) {
	$say( 'ok', "Traductions {$locale} à jour (" . ( $up_to_date + $changed ) . ' éléments)' );
}
WP_CLI::halt( $failures ? 1 : ( 'check' === $mode && $todo ? 2 : 0 ) );
