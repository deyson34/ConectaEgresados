<%-- 
    Document   : dashboard
    Created on : 25 set. 2026, 8:01:18 p. m.
    Author     : Usuario
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="com.conectaegresados.model.Usuario"%>
<%@page import="com.conectaegresados.dao.DatabaseConnection"%>
<%@page import="java.sql.*"%>
<%@page import="java.util.Calendar"%>
<%
    Usuario usuario = (Usuario) session.getAttribute("usuarioLogueado");
    if (usuario == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    boolean esAdmin = (usuario.getIdRol() == 1);

    int hora = Calendar.getInstance().get(Calendar.HOUR_OF_DAY);
    String saludo = (hora < 12) ? "Buenos días" : (hora < 19) ? "Buenas tardes" : "Buenas noches";
%>
<%!
    private String escaparHtml(String valor) {
        if (valor == null) return "";
        return valor.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
                .replace("\"", "&quot;").replace("'", "&#39;");
    }
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>ConectaEgresados - Panel Principal</title>
    <%@ include file="includes/bootstrap-head.jspf" %>
    <style>
        .novedades-grid { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 20px; }
        .novedades-panel { min-width: 0; }
        .novedades-cabecera { display: flex; align-items: center; justify-content: space-between; gap: 12px; margin-bottom: 12px; }
        .novedades-cabecera h2 { margin: 0; color: #6ee7b7; font-size: 19px; }
        .novedades-cabecera a { color: #6ee7b7; font-size: 13px; font-weight: 600; white-space: nowrap; }
        .novedad-item { padding: 14px 0; border-top: 1px solid rgba(255,255,255,0.12); }
        .novedad-item h3 { margin: 0 0 6px; color: #fff; font-size: 16px; }
        .novedad-item p { margin: 0 0 8px; color: #cbd5e1; font-size: 13px; }
        .novedad-meta { color: #94a3b8; font-size: 12px; }
        .novedad-vacia { color: #94a3b8; font-size: 14px; padding: 12px 0 4px; }
        .novedad-detalle { display: inline-block; margin-top: 8px; color: #6ee7b7; font-size: 13px; font-weight: 600; }
        @media (max-width: 760px) {
            .novedades-grid { grid-template-columns: 1fr; }
        }
    </style>
</head>
<body class="dashboard-body">
    <jsp:include page="sidebar.jsp" />

    <div class="content">
        <!-- 🎯 AQUÍ ENVOLVEMOS TODO EN EL CONTENEDOR CENTRADO -->
        <div class="dashboard-container">

            <div class="welcome-card">
                <div class="welcome-text">
                    <p class="welcome-greeting"><%= saludo %></p>
                    <h1>¡Bienvenido, <span class="welcome-nombre"><%= usuario.getNombres() %></span>!</h1>
                    <p class="welcome-role">Has iniciado sesión como <strong><%= usuario.getNombreRol() %></strong>. Aquí tenés un acceso rápido a lo más usado.</p>
                    <div class="welcome-actions">
                        <% if (esAdmin) { %>
                            <a href="admin_usuarios.jsp" class="welcome-btn welcome-btn-solid">Gestionar usuarios</a>
                            <a href="admin_reportes.jsp" class="welcome-btn welcome-btn-outline">Ver reportes</a>
                        <% } else { %>
                            <a href="directorio.jsp" class="welcome-btn welcome-btn-solid">Ver directorio</a>
                            <a href="cursos.jsp" class="welcome-btn welcome-btn-outline">Explorar cursos</a>
                        <% } %>
                    </div>
                </div>

                <div class="welcome-illustration">
                    <svg width="120" height="120" viewBox="0 0 150 150" xmlns="http://www.w3.org/2000/svg">
                        <circle cx="75" cy="75" r="70" fill="rgba(16,185,129,0.12)"/>
                        <circle cx="75" cy="75" r="52" fill="rgba(16,185,129,0.18)"/>
                        <circle cx="75" cy="72" r="36" fill="#10b981"/>
                        <path d="M75 50 L104 62 L75 72 L46 62 Z" fill="#d1fae5"/>
                        <path d="M60 66 V80 C60 86 66.5 91 75 91 C83.5 91 90 86 90 80 V66"
                              fill="none" stroke="#052e26" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>
                        <line x1="104" y1="62" x2="104" y2="78" stroke="#052e26" stroke-width="3" stroke-linecap="round"/>
                        <circle cx="30" cy="30" r="4" fill="#10b981" opacity="0.6"/>
                        <circle cx="128" cy="40" r="3" fill="#d1fae5" opacity="0.7"/>
                        <circle cx="120" cy="118" r="5" fill="#10b981" opacity="0.5"/>
                        <circle cx="24" cy="112" r="3" fill="#d1fae5" opacity="0.6"/>
                    </svg>
                </div>
            </div>

            <% if (esAdmin) { %>
                <div class="card card-acento card-morado">
                    <h3>Panel de Administrador</h3>
                    <p>Tenés acceso a todas las opciones de gestión en el menú lateral izquierdo: usuarios, egresados, reportes y configuración del sistema.</p>
                </div>
            <% } %>

            <section aria-labelledby="novedades-titulo">
                <h2 id="novedades-titulo" style="color:#fff; font-size:22px; margin:0 0 16px;">Novedades para explorar</h2>
                <div class="novedades-grid">
                    <section class="card novedades-panel" aria-labelledby="cursos-nuevos-titulo">
                        <div class="novedades-cabecera">
                            <h2 id="cursos-nuevos-titulo">🎓 Cursos próximos</h2>
                            <a href="cursos.jsp">Ver todos</a>
                        </div>
                        <%
                            try (Connection conn = DatabaseConnection.getConnection();
                                 PreparedStatement stmt = conn.prepareStatement(
                                    "SELECT id_curso, titulo, descripcion, instructor, fecha_inicio " +
                                    "FROM curso WHERE estado = 'activo' " +
                                    "AND (fecha_fin IS NULL OR fecha_fin >= CURRENT_DATE) " +
                                    "ORDER BY fecha_inicio ASC LIMIT 2");
                                 ResultSet rs = stmt.executeQuery()) {
                                boolean hayCursos = false;
                                while (rs.next()) {
                                    hayCursos = true;
                                    int idCurso = rs.getInt("id_curso");
                                    String tituloCurso = rs.getString("titulo");
                                    String descripcionCurso = rs.getString("descripcion");
                                    if (descripcionCurso != null && descripcionCurso.length() > 140) {
                                        descripcionCurso = descripcionCurso.substring(0, 140) + "...";
                                    }
                                    String instructor = rs.getString("instructor");
                                    String fechaInicio = rs.getString("fecha_inicio");
                        %>
                                    <article class="novedad-item">
                                        <h3><%= escaparHtml(tituloCurso) %></h3>
                                        <p><%= escaparHtml(descripcionCurso != null ? descripcionCurso : "Sin descripción disponible.") %></p>
                                        <div class="novedad-meta">
                                            Instructor: <%= escaparHtml(instructor != null ? instructor : "Por definir") %>
                                            · Inicio: <%= escaparHtml(fechaInicio) %>
                                        </div>
                                        <a class="novedad-detalle" href="curso_detalle.jsp?id=<%= idCurso %>">Ver curso →</a>
                                    </article>
                        <%
                                }
                                if (!hayCursos) {
                        %>
                                    <p class="novedad-vacia">No hay cursos próximos disponibles por ahora.</p>
                        <%
                                }
                            } catch (Exception e) {
                                application.log("No se pudieron cargar los cursos destacados del panel.", e);
                        %>
                                <p class="novedad-vacia">No se pudieron cargar los cursos en este momento.</p>
                        <%
                            }
                        %>
                    </section>

                    <section class="card novedades-panel" aria-labelledby="ofertas-nuevas-titulo">
                        <div class="novedades-cabecera">
                            <h2 id="ofertas-nuevas-titulo">💼 Ofertas recientes</h2>
                            <a href="ofertas.jsp">Ver todas</a>
                        </div>
                        <%
                            try (Connection conn = DatabaseConnection.getConnection();
                                 PreparedStatement stmt = conn.prepareStatement(
                                    "SELECT id_oferta, titulo, empresa, sector, lugar, fecha_cierre " +
                                    "FROM oferta_laboral WHERE activa = 1 " +
                                    "AND (fecha_cierre IS NULL OR fecha_cierre >= CURRENT_DATE) " +
                                    "ORDER BY fecha_publicacion DESC LIMIT 2");
                                 ResultSet rs = stmt.executeQuery()) {
                                boolean hayOfertas = false;
                                while (rs.next()) {
                                    hayOfertas = true;
                                    int idOferta = rs.getInt("id_oferta");
                                    String tituloOferta = rs.getString("titulo");
                                    String empresa = rs.getString("empresa");
                                    String sector = rs.getString("sector");
                                    String lugar = rs.getString("lugar");
                                    String fechaCierre = rs.getString("fecha_cierre");
                        %>
                                    <article class="novedad-item">
                                        <h3><%= escaparHtml(tituloOferta) %></h3>
                                        <p><%= escaparHtml(empresa) %></p>
                                        <div class="novedad-meta">
                                            <%= escaparHtml(sector != null ? sector : "Sector no especificado") %>
                                            · <%= escaparHtml(lugar != null ? lugar : "Ubicación no especificada") %>
                                            <% if (fechaCierre != null) { %> · Cierra: <%= escaparHtml(fechaCierre) %><% } %>
                                        </div>
                                        <a class="novedad-detalle" href="oferta_detalle.jsp?id=<%= idOferta %>">Ver oferta →</a>
                                    </article>
                        <%
                                }
                                if (!hayOfertas) {
                        %>
                                    <p class="novedad-vacia">No hay ofertas vigentes disponibles por ahora.</p>
                        <%
                                }
                            } catch (Exception e) {
                                application.log("No se pudieron cargar las ofertas destacadas del panel.", e);
                        %>
                                <p class="novedad-vacia">No se pudieron cargar las ofertas en este momento.</p>
                        <%
                            }
                        %>
                    </section>
                </div>
            </section>

        </div>
    </div>
</body>
</html>