/**
 * ==========================================================================
 * STAFFINC CX DESIGN SYSTEM v1.4.1 — Shared Layout
 * --------------------------------------------------------------------------
 * Renders the sidebar, top navbar and footer for every demo page from one
 * source of truth, so layout changes propagate everywhere.
 *
 * USAGE
 *   1. Load AFTER bootstrap.bundle.min.js and BEFORE material-dashboard.js
 *      (material-dashboard.js binds to the injected element ids on load).
 *   2. Configure per page via <body> data attributes:
 *        data-staffinc-page        -> active nav id ("dashboard", "components", ...)
 *        data-staffinc-breadcrumb  -> JSON array, e.g.
 *            [{"label":"Staffinc CX","href":"dashboard.html"},{"label":"Dashboard"}]
 *        data-staffinc-layout      -> "app" (default) | "auth" (no chrome)
 *   3. Page content lives inside <main class="main-content ...">.
 *
 * REACT / NEXT.JS MAPPING
 *   The NAV_ITEMS + NAV_GROUPS constants below map 1:1 to a React <Sidebar/>
 *   component; renderAppLayout() maps to <AppLayout>{children}</AppLayout>.
 * ==========================================================================
 */
(function () {
  'use strict';

  /* ------------------------------------------------------------------ */
  /* Navigation configuration — single source of truth                  */
  /* ------------------------------------------------------------------ */
  var NAV_GROUPS = [
    {
      label: 'Menu',
      items: [
        { id: 'dashboard',     href: 'dashboard.html',     icon: 'dashboard',       label: 'Dashboard' },
        { id: 'components',    href: 'components.html',    icon: 'design_services', label: 'Components' },
        { id: 'forms',         href: 'forms.html',         icon: 'dynamic_form',    label: 'Forms' },
        { id: 'tables',        href: 'tables.html',        icon: 'table_chart',     label: 'Tables' },
        { id: 'notifications', href: 'notifications.html', icon: 'notifications',   label: 'Notifications' },
        { id: 'profile',       href: 'profile.html',       icon: 'person',          label: 'Profile' }
      ]
    },
    {
      label: 'Account',
      items: [
        { id: 'login', href: 'login.html', icon: 'login',         label: 'Authentication' },
        { id: '404',   href: '404.html',   icon: 'error_outline', label: 'Error 404' }
      ]
    }
  ];

  var USER = {
    name: 'Admin User',
    role: 'Super Admin',
    initials: 'AU'
  };

  var BRAND = {
    name: 'Staffinc CX',
    logo: '../assets/img/staffinc-cx.png',
    logoFallback: '../assets/img/staffinc-cx.webp'
  };

  /* ------------------------------------------------------------------ */
  /* Helpers                                                             */
  /* ------------------------------------------------------------------ */
  function el(html) {
    var t = document.createElement('template');
    t.innerHTML = html.trim();
    return t.content.firstElementChild;
  }

  function esc(s) {
    return String(s).replace(/&/g, '&amp;').replace(/</g, '&lt;')
      .replace(/>/g, '&gt;').replace(/"/g, '&quot;');
  }

  /* Logo image with graceful fallback to the PNG master. */
  function logoHtml(brand, cls, alt) {
    return '<img src="' + brand.logo + '" class="' + cls + '" alt="' + esc(alt) + '"' +
      ' onerror="this.onerror=null;this.src=\'' + brand.logoFallback + '\';">';
  }

  /* ------------------------------------------------------------------ */
  /* Sidebar                                                             */
  /* ------------------------------------------------------------------ */
  function buildSidenav(activeId) {
    var items = '';
    NAV_GROUPS.forEach(function (group) {
      items += '<li class="nav-heading">' + esc(group.label) + '</li>';
      group.items.forEach(function (item) {
        var isActive = item.id === activeId;
        items +=
          '<li class="nav-item">' +
            '<a class="nav-link' + (isActive ? ' active' : '') + '"' +
              (isActive ? ' aria-current="page"' : '') +
              ' href="' + item.href + '">' +
              '<i class="material-icons-round" aria-hidden="true">' + item.icon + '</i>' +
              '<span class="nav-link-text ms-1">' + esc(item.label) + '</span>' +
            '</a>' +
          '</li>';
      });
    });

    return (
      '<aside class="sidenav navbar navbar-vertical navbar-expand-xs border-0 ' +
        'border-radius-xl my-3 fixed-start ms-3 bg-white staffinc-sidenav" ' +
        'id="sidenav-main" aria-label="Main navigation">' +
        '<div class="sidenav-header">' +
          '<i class="material-icons-round sidenav-close d-none d-xl-none" id="iconSidenav" ' +
            'aria-hidden="true" title="Close menu">close</i>' +
          '<a class="navbar-brand m-0" href="dashboard.html">' +
            logoHtml(BRAND, 'navbar-brand-img', BRAND.name) +
          '</a>' +
        '</div>' +
        '<hr class="horizontal light mt-0 mb-2">' +
        '<div class="collapse navbar-collapse w-auto max-height-vh-100" id="sidenav-collapse-main">' +
          '<ul class="navbar-nav w-100">' + items + '</ul>' +
        '</div>' +
        '<div class="staffinc-sidenav-footer">' +
          '<span class="avatar avatar-sm staffinc-avatar-initials" aria-hidden="true">' +
            esc(USER.initials) + '</span>' +
          '<span class="staffinc-user-info">' +
            '<span class="staffinc-user-name d-block">' + esc(USER.name) + '</span>' +
            '<span class="staffinc-user-role d-block">' + esc(USER.role) + '</span>' +
          '</span>' +
          '<a class="staffinc-logout" href="login.html" title="Log out" aria-label="Log out">' +
            '<i class="material-icons-round" aria-hidden="true">logout</i></a>' +
        '</div>' +
      '</aside>'
    );
  }

  /* ------------------------------------------------------------------ */
  /* Navbar                                                              */
  /* ------------------------------------------------------------------ */
  function buildBreadcrumb(json) {
    var crumbs;
    try { crumbs = JSON.parse(json || '[]'); } catch (e) { crumbs = []; }
    if (!crumbs.length) crumbs = [{ label: 'Dashboard' }];
    return crumbs.map(function (c, i) {
      var isLast = i === crumbs.length - 1;
      if (isLast) {
        return '<li class="breadcrumb-item text-sm text-dark active" aria-current="page">' +
          esc(c.label) + '</li>';
      }
      return '<li class="breadcrumb-item text-sm">' +
        (c.href
          ? '<a class="opacity-8 text-dark" href="' + c.href + '">' + esc(c.label) + '</a>'
          : esc(c.label)) +
        '</li>';
    }).join('');
  }

  function buildNavbar(page, breadcrumbJson) {
    return (
      '<nav class="navbar navbar-main navbar-expand-lg px-0 mx-3 shadow-none ' +
        'border-radius-xl staffinc-navbar" id="navbarBlur" data-scroll="true">' +
        '<div class="container-fluid py-1 px-3">' +
          '<nav aria-label="breadcrumb">' +
            '<ol class="breadcrumb bg-transparent mb-0 pb-0 px-0 me-sm-6 me-5">' +
              buildBreadcrumb(breadcrumbJson) +
            '</ol>' +
          '</nav>' +
          '<div class="collapse navbar-collapse mt-sm-0 mt-2 me-md-0 me-sm-4" id="navbar">' +
            '<div class="ms-md-auto pe-md-3 d-flex align-items-center">' +
              '<div class="input-group input-group-outline staffinc-navbar-search d-none d-md-flex">' +
                '<label class="form-label" for="staffincNavSearch">Type here...</label>' +
                '<input type="text" class="form-control" id="staffincNavSearch" ' +
                  'placeholder="Search" aria-label="Search">' +
              '</div>' +
            '</div>' +
            '<ul class="navbar-nav d-flex align-items-center justify-content-end">' +
              '<li class="nav-item dropdown pe-3 d-flex align-items-center">' +
                '<a class="nav-link text-body p-0 position-relative" href="javascript:;" ' +
                  'id="notifDropdown" data-bs-toggle="dropdown" aria-expanded="false" ' +
                  'aria-label="Notifications">' +
                  '<i class="material-icons-round" aria-hidden="true">notifications_none</i>' +
                  '<span class="notif-dot" aria-hidden="true"></span>' +
                '</a>' +
                '<ul class="dropdown-menu dropdown-menu-end px-2 py-3 me-sm-n4" ' +
                  'aria-labelledby="notifDropdown" style="min-width:20rem">' +
                  '<li class="dropdown-header d-flex justify-content-between align-items-center">' +
                    '<span>Notifications</span>' +
                    '<a href="notifications.html" class="text-decoration-none">View all</a>' +
                  '</li>' +
                  '<li><hr class="dropdown-divider"></li>' +
                  '<li><a class="dropdown-item border-radius-md" href="tables.html">' +
                    '<span class="icon-chip icon-chip-sm icon-chip-success me-2">' +
                      '<i class="material-icons-round" aria-hidden="true">check_circle</i></span>' +
                    '<span class="d-flex flex-column"><span class="fw-semibold text-sm">Deployment batch #B-2412 completed</span>' +
                    '<span class="text-xs text-secondary">12 minutes ago</span></span></a></li>' +
                  '<li><a class="dropdown-item border-radius-md" href="tables.html">' +
                    '<span class="icon-chip icon-chip-sm icon-chip-warning me-2">' +
                      '<i class="material-icons-round" aria-hidden="true">pending</i></span>' +
                    '<span class="d-flex flex-column"><span class="fw-semibold text-sm">3 onboarding tasks need review</span>' +
                    '<span class="text-xs text-secondary">1 hour ago</span></span></a></li>' +
                  '<li><a class="dropdown-item border-radius-md" href="profile.html">' +
                    '<span class="icon-chip icon-chip-sm icon-chip-info me-2">' +
                      '<i class="material-icons-round" aria-hidden="true">person</i></span>' +
                    '<span class="d-flex flex-column"><span class="fw-semibold text-sm">New member joined Merchant Mapping</span>' +
                    '<span class="text-xs text-secondary">Yesterday</span></span></a></li>' +
                '</ul>' +
              '</li>' +
              '<li class="nav-item dropdown d-flex align-items-center">' +
                '<a class="nav-link d-flex align-items-center p-0 text-body" href="javascript:;" ' +
                  'id="userDropdown" data-bs-toggle="dropdown" aria-expanded="false" ' +
                  'aria-label="Account menu">' +
                  '<span class="avatar avatar-sm staffinc-avatar-initials me-2" aria-hidden="true">' +
                    esc(USER.initials) + '</span>' +
                  '<i class="material-icons-round" style="font-size:1.125rem" aria-hidden="true">expand_more</i>' +
                '</a>' +
                '<ul class="dropdown-menu dropdown-menu-end" aria-labelledby="userDropdown">' +
                  '<li><a class="dropdown-item" href="profile.html">' +
                    '<i class="material-icons-round" aria-hidden="true">person</i>Profile</a></li>' +
                  '<li><a class="dropdown-item" href="components.html">' +
                    '<i class="material-icons-round" aria-hidden="true">tune</i>Preferences</a></li>' +
                  '<li><hr class="dropdown-divider"></li>' +
                  '<li><a class="dropdown-item" href="login.html">' +
                    '<i class="material-icons-round" aria-hidden="true">logout</i>Log out</a></li>' +
                '</ul>' +
              '</li>' +
              '<li class="nav-item d-xl-none ps-3 d-flex align-items-center">' +
                '<a href="javascript:;" class="staffinc-nav-toggle nav-link text-body p-0" id="iconNavbarSidenav" ' +
                  'aria-label="Toggle sidebar">' +
                  '<div class="sidenav-toggler-inner">' +
                    '<i class="sidenav-toggler-line"></i>' +
                    '<i class="sidenav-toggler-line"></i>' +
                    '<i class="sidenav-toggler-line"></i>' +
                  '</div>' +
                '</a>' +
              '</li>' +
            '</ul>' +
          '</div>' +
        '</div>' +
      '</nav>'
    );
  }

  /* ------------------------------------------------------------------ */
  /* Footer                                                              */
  /* ------------------------------------------------------------------ */
  function buildFooter() {
    return (
      '<footer class="staffinc-footer">' +
        '<span>&copy; 2026 Staffinc CX &mdash; Design System v1.4.1</span>' +
        '<span>Built on <a href="https://www.creative-tim.com/product/material-dashboard" ' +
          'target="_blank" rel="noopener">Material Dashboard 2</a> by Creative Tim</span>' +
      '</footer>'
    );
  }

  /* ------------------------------------------------------------------ */
  /* Render                                                              */
  /* ------------------------------------------------------------------ */
  function render() {
    var body = document.body;
    var mode = body.getAttribute('data-staffinc-layout') || 'app';
    if (mode === 'auth') return;

    var activePage = body.getAttribute('data-staffinc-page') || 'dashboard';
    var breadcrumbJson = body.getAttribute('data-staffinc-breadcrumb');
    var main = document.querySelector('main.main-content');

    body.classList.add('g-sidenav-show');

    if (!document.getElementById('sidenav-main')) {
      body.insertBefore(el(buildSidenav(activePage)), body.firstChild);
    }

    if (main) {
      if (!document.getElementById('navbarBlur')) {
        main.insertBefore(el(buildNavbar(activePage, breadcrumbJson)), main.firstChild);
      }
      if (!main.querySelector('.staffinc-footer')) {
        main.appendChild(el(buildFooter()));
      }
    }
  }

  /* Render synchronously when the script is loaded at the end of <body>,
     so material-dashboard.js (loaded right after) can bind to the ids. */
  if (document.body) {
    render();
  } else {
    document.addEventListener('DOMContentLoaded', render);
  }

  /* ------------------------------------------------------------------ */
  /* Shared UI helpers (toasts) — used by demo pages                     */
  /* ------------------------------------------------------------------ */
  window.StaffincUI = window.StaffincUI || {};

  /**
   * StaffincUI.showToast({ title, message, type })
   * type: success | info | warning | danger (default success)
   */
  window.StaffincUI.showToast = function (opts) {
    opts = opts || {};
    var type = opts.type || 'success';
    var icons = {
      success: 'check_circle', info: 'info',
      warning: 'warning_amber', danger: 'error'
    };
    var colors = {
      success: 'text-success', info: 'text-info',
      warning: 'text-warning', danger: 'text-danger'
    };

    var container = document.getElementById('staffincToastContainer');
    if (!container) {
      container = el('<div class="toast-container position-fixed bottom-0 end-0 p-3" id="staffincToastContainer"></div>');
      document.body.appendChild(container);
    }

    var toast = el(
      '<div class="toast" role="alert" aria-live="assertive" aria-atomic="true">' +
        '<div class="toast-header">' +
          '<i class="material-icons-round ' + (colors[type] || colors.success) + ' me-2" ' +
            'aria-hidden="true">' + (icons[type] || icons.success) + '</i>' +
          '<strong class="me-auto">' + esc(opts.title || 'Staffinc CX') + '</strong>' +
          '<small class="text-body">just now</small>' +
          '<button type="button" class="btn-close ms-2 mb-1" data-bs-dismiss="toast" ' +
            'aria-label="Close"></button>' +
        '</div>' +
        '<div class="toast-body">' + esc(opts.message || '') + '</div>' +
      '</div>'
    );

    container.appendChild(toast);
    var t = new bootstrap.Toast(toast, { delay: opts.delay || 3500 });
    t.show();
    toast.addEventListener('hidden.bs.toast', function () { toast.remove(); });
    return t;
  };
})();