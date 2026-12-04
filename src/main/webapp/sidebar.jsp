<%-- 
    Document   : sidebar
    Created on : 26 set. 2026, 9:26:30?a.�m.
    Author     : Usuario
--%>

<%@page import="com.conectaegresados.model.Usuario"%>
<%
    Usuario usuario = (Usuario) session.getAttribute("usuarioLogueado");
    if (usuario == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    boolean esAdmin = (usuario.getIdRol() == 1);
    String paginaActual = request.getRequestURI();
%>
<nav class="sidebar navbar-dark" aria-label="Navegación principal">
    <div class="sidebar-header">
        <h2 class="navbar-brand">ConectaEgresados</h2>
        <button class="navbar-toggler" type="button" data-bs-toggle="collapse"
                data-bs-target="#mainSidebarMenu" aria-controls="mainSidebarMenu"
                aria-expanded="false" aria-label="Abrir o cerrar el menú">
            <span class="navbar-toggler-icon"></span>
        </button>
    </div>

    <div class="collapse sidebar-menu" id="mainSidebarMenu">
        <div class="user-info">
            <%= usuario.getNombres() %> <%= usuario.getApellidos() %><br>
            <span class="badge <%= esAdmin ? "admin" : "egresado" %>"><%= usuario.getNombreRol() %></span>
        </div>

        <div class="sidebar-links navbar-nav">
            <a href="dashboard.jsp" class="nav-link <%= paginaActual.contains("dashboard") ? "active" : "" %>">Inicio</a>
            <a href="perfil.jsp" class="nav-link <%= paginaActual.contains("perfil") ? "active" : "" %>">Mi Perfil</a>
            <a href="directorio.jsp" class="nav-link <%= paginaActual.contains("directorio") ? "active" : "" %>">Directorio</a>
            <a href="cursos.jsp" class="nav-link <%= paginaActual.contains("curso") ? "active" : "" %>">Cursos</a>
            <a href="mis_cursos.jsp" class="nav-link <%= paginaActual.contains("mis_cursos") ? "active" : "" %>">Mis Cursos</a>
            <a href="ofertas.jsp" class="nav-link <%= paginaActual.contains("oferta") ? "active" : "" %>">Ofertas</a>
            <a href="mis_postulaciones.jsp" class="nav-link <%= paginaActual.contains("postulacion") ? "active" : "" %>">Mis Postulaciones</a>
            <a href="eventos.jsp" class="nav-link <%= paginaActual.contains("evento") ? "active" : "" %>">Eventos</a>
            <a href="mis_eventos.jsp" class="nav-link <%= paginaActual.contains("mis_eventos") ? "active" : "" %>">Mis Eventos</a>
            <a href="foro.jsp" class="nav-link <%= paginaActual.contains("foro") || paginaActual.contains("hilo") || paginaActual.contains("publicacion") ? "active" : "" %>">Foro</a>

            <% if (esAdmin) { %>
                <div class="section-title">Admin</div>
                <a href="api-docs.jsp" class="nav-link admin-only <%= paginaActual.contains("api-docs") ? "active" : "" %>">Probar API</a>
                <a href="admin_usuarios.jsp" class="nav-link admin-only <%= paginaActual.contains("admin_usuarios") ? "active" : "" %>">Usuarios</a>
                <a href="admin_cursos.jsp" class="nav-link admin-only <%= paginaActual.contains("admin_cursos") ? "active" : "" %>">Cursos</a>
                <a href="admin_ofertas.jsp" class="nav-link admin-only <%= paginaActual.contains("admin_ofertas") ? "active" : "" %>">Ofertas</a>
                <a href="admin_eventos.jsp" class="nav-link admin-only <%= paginaActual.contains("admin_eventos") ? "active" : "" %>">Eventos</a>
                <a href="admin_reportes.jsp" class="nav-link admin-only <%= paginaActual.contains("admin_reportes") ? "active" : "" %>">Reportes</a>
            <% } %>

            <a href="logout" class="nav-link logout">Salir</a>
        </div>
    </div>
</nav>