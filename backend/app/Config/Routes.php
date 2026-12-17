<?php

use CodeIgniter\Router\RouteCollection;

/**
 * @var RouteCollection $routes
 */
$routes->group('api', static function (RouteCollection $routes) {
    $routes->get('contacts', 'Api\Contacts::index');
    $routes->get('contacts/check', 'Api\Contacts::check'); // harus di atas (:segment)
    $routes->get('contacts/(:segment)', 'Api\Contacts::show/$1');
    $routes->post('contacts', 'Api\Contacts::create');
    $routes->put('contacts/(:segment)', 'Api\Contacts::update/$1');
    $routes->delete('contacts/(:segment)', 'Api\Contacts::delete/$1');

    // Preflight CORS
    $routes->options('(:any)', static fn () => response()->setStatusCode(204));
});
