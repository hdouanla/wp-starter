<?php
/**
 * Liste les langues installées en trop, une par ligne : ni celle voulue, ni celle du site, ni celle
 * d'un compte ou de Polylang. Ne modifie rien.
 *
 * Usage : wp eval-file scripts/php/extra-languages.php <langue voulue>
 */

if ( ! defined( 'WP_CLI' ) || ! WP_CLI ) {
	fwrite( STDERR, "This script must be run through `wp eval-file`.\n" );
	exit( 1 );
}
if ( empty( $args[0] ) ) {
	WP_CLI::error( 'Usage: extra-languages.php <wanted language>' );
}

$installed = get_available_languages();
foreach ( array( 'plugins', 'themes' ) as $type ) {
	foreach ( wp_get_installed_translations( $type ) as $by_locale ) {
		$installed = array_merge( $installed, array_keys( $by_locale ) );
	}
}

$used = array( 'en_US', $args[0], get_locale() );
foreach ( get_users( array( 'fields' => 'ID' ) ) as $user_id ) {
	$used[] = get_user_meta( $user_id, 'locale', true );
}
if ( function_exists( 'pll_languages_list' ) ) {
	$used = array_merge( $used, (array) pll_languages_list( array( 'fields' => 'locale' ) ) );
}

foreach ( array_diff( array_unique( $installed ), $used ) as $locale ) {
	echo $locale, "\n";
}
