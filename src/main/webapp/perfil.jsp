<%-- 
    Document   : perfil
    Created on : 25 set. 2026, 8:56:01 p. m.
    Author     : Usuario
--%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="com.conectaegresados.model.Usuario"%>
<%@page import="java.sql.*"%>
<%@page import="com.conectaegresados.dao.DatabaseConnection"%>
<%
    Usuario usuario = (Usuario) session.getAttribute("usuarioLogueado");
    if (usuario == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    int idUsuario = usuario.getIdUsuario();
    boolean esAdmin = (usuario.getIdRol() == 1);
    
    Connection conn = DatabaseConnection.getConnection();
    String carrera = "";
    int anioEgreso = 0;
    String linkedin = "";
    String biografia = "";
    String situacionActual = "sin_actualizar";
    
    try (PreparedStatement pstmt = conn.prepareStatement(
            "SELECT carrera, anio_egreso, linkedin, biografia, situacion_actual FROM perfil_egresado WHERE id_usuario = ?")) {
        pstmt.setInt(1, idUsuario);
        ResultSet rs = pstmt.executeQuery();
        if (rs.next()) {
            carrera = rs.getString("carrera") != null ? rs.getString("carrera") : "No especificado";
            anioEgreso = rs.getInt("anio_egreso");
            linkedin = rs.getString("linkedin") != null ? rs.getString("linkedin") : "";
            biografia = rs.getString("biografia") != null ? rs.getString("biografia") : "Sin biografía";
            situacionActual = rs.getString("situacion_actual") != null
                    ? rs.getString("situacion_actual") : "sin_actualizar";
        }
    } catch (Exception e) {
        carrera = "Error al cargar";
    }
    String situacionTexto;
    switch (situacionActual) {
        case "trabaja": situacionTexto = "Trabaja actualmente"; break;
        case "estudia": situacionTexto = "Estudia o lleva cursos de capacitación"; break;
        case "practicas": situacionTexto = "Realiza prácticas o pasantía"; break;
        case "sin_trabajo": situacionTexto = "No trabaja ni realiza prácticas/pasantías"; break;
        default: situacionTexto = "Sin actualizar"; break;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Mi Perfil - ConectaEgresados</title>
    <%@ include file="includes/bootstrap-head.jspf" %>
    
    <!-- Estilos locales MÍNIMOS (solo lo específico del perfil) -->
    <style>
        .perfil-info-row { display: flex; margin-bottom: 10px; flex-wrap: wrap; }
        .perfil-info-label { font-weight: 600; color: #6ee7b7; width: 180px; font-size: 14px; }
        .perfil-info-value { color: #ffffff; font-size: 14px; flex: 1; }
        .perfil-item { border-left: 3px solid #10b981; padding-left: 15px; margin-bottom: 15px; }
        .perfil-item strong { color: #ffffff; }
        .perfil-item small { color: #94a3b8; font-size: 12px; }
        .perfil-vacio { color: #94a3b8; font-size: 14px; }
        .perfil-habilidad { background: rgba(16,185,129,0.15); color: #6ee7b7; padding: 5px 12px; border-radius: 999px; font-size: 12px; margin-right: 6px; display: inline-block; margin-bottom: 6px; }
        .perfil-btn-edit { background: #10b981; color: #052e26; padding: 10px 24px; border-radius: 999px; font-size: 14px; font-weight: 600; text-decoration: none; display: inline-block; transition: background 0.2s, transform 0.2s; }
        .perfil-btn-edit:hover { background: #d1fae5; transform: translateY(-1px); text-decoration: none; }
        .perfil-seccion-titulo { color: #34d399 !important; font-size: 18px; font-weight: 700; margin-bottom: 15px; padding-bottom: 8px; border-bottom: 1px solid rgba(255,255,255,0.1); }
    </style>
</head>
<body class="body">
    <jsp:include page="sidebar.jsp" />
    
    <div class="content" style="max-width: 950px;">
        <!-- Título estilo welcome (usa clases globales) -->
        <div class="dir-greeting">👤 Cuenta</div>
        <h1 class="dir-titulo">Mi Perfil</h1>
        <p style="color:#cbd5e1; margin-bottom:25px; font-size:15px;">Revisa y actualiza tu información personal, académica y profesional</p>
        
        <!-- Datos Personales -->
        <div class="card">
            <h2 class="perfil-seccion-titulo">👤 Datos Personales</h2>
            <div class="perfil-info-row"><div class="perfil-info-label">Nombre completo:</div><div class="perfil-info-value"><%= usuario.getNombres() %> <%= usuario.getApellidos() %></div></div>
            <div class="perfil-info-row"><div class="perfil-info-label">DNI / C.E.:</div><div class="perfil-info-value"><%= usuario.getDniCe() %></div></div>
            <div class="perfil-info-row"><div class="perfil-info-label">Correo:</div><div class="perfil-info-value"><%= usuario.getCorreo() %></div></div>
            <div class="perfil-info-row"><div class="perfil-info-label">Teléfono:</div><div class="perfil-info-value"><%= usuario.getTelefono() != null ? usuario.getTelefono() : "No especificado" %></div></div>
            <div class="perfil-info-row"><div class="perfil-info-label">Ciudad / País:</div><div class="perfil-info-value"><%= usuario.getCiudadPais() != null ? usuario.getCiudadPais() : "No especificado" %></div></div>
            <div class="perfil-info-row"><div class="perfil-info-label">Rol:</div><div class="perfil-info-value"><span class="badge <%= esAdmin ? "admin" : "egresado" %>"><%= usuario.getNombreRol() %></span></div></div>
            <br>
            <a href="editar_perfil.jsp" class="perfil-btn-edit">✏️ Editar Perfil</a>
        </div>
        
        <!-- Información de Egresado -->
        <div class="card">
            <h2 class="perfil-seccion-titulo">🎓 Información de Egresado</h2>
            <div class="perfil-info-row"><div class="perfil-info-label">Carrera:</div><div class="perfil-info-value"><%= carrera %></div></div>
            <div class="perfil-info-row"><div class="perfil-info-label">Año de egreso:</div><div class="perfil-info-value"><%= anioEgreso > 0 ? anioEgreso : "No especificado" %></div></div>
            <div class="perfil-info-row"><div class="perfil-info-label">Situación actual:</div><div class="perfil-info-value"><%= situacionTexto %></div></div>
            <div class="perfil-info-row"><div class="perfil-info-label">LinkedIn:</div><div class="perfil-info-value"><%= !linkedin.isEmpty() ? "<a href='" + linkedin + "' target='_blank' style='color:#6ee7b7;'>" + linkedin + "</a>" : "No especificado" %></div></div>
            <div class="perfil-info-row"><div class="perfil-info-label">Biografía:</div><div class="perfil-info-value" style="line-height:1.6;"><%= biografia %></div></div>
        </div>
        
        <!-- Información Académica -->
        <div class="card">
            <h2 class="perfil-seccion-titulo">📜 Información Académica</h2>
            <%
                try (PreparedStatement pstmt = conn.prepareStatement(
                        "SELECT grado_obtenido, anio_graduacion, institucion FROM informacion_academica WHERE id_usuario = ? ORDER BY anio_graduacion DESC")) {
                    pstmt.setInt(1, idUsuario);
                    ResultSet rs = pstmt.executeQuery();
                    boolean hayDatos = false;
                    while (rs.next()) {
                        hayDatos = true;
                        String grado = rs.getString("grado_obtenido");
                        int anio = rs.getInt("anio_graduacion");
                        String institucion = rs.getString("institucion");
            %>
                        <div class="perfil-item">
                            <strong><%= grado %></strong> - <%= institucion %><br>
                            <small>Año: <%= anio %></small>
                        </div>
            <%
                    }
                    if (!hayDatos) {
                        out.println("<p class='perfil-vacio'>No hay información académica registrada. <a href='editar_perfil.jsp' style='color:#6ee7b7;'>Agregar ahora</a></p>");
                    }
                } catch (Exception e) {
                    out.println("<p style='color:#fca5a5;'>Error: " + e.getMessage() + "</p>");
                }
            %>
        </div>
        
        <!-- Experiencia Laboral -->
        <div class="card">
            <h2 class="perfil-seccion-titulo">💼 Experiencia Laboral</h2>
            <%
                try (PreparedStatement pstmt = conn.prepareStatement(
                        "SELECT empresa, cargo, fecha_inicio, fecha_fin, es_actual, sector FROM experiencia_laboral WHERE id_usuario = ? ORDER BY fecha_inicio DESC")) {
                    pstmt.setInt(1, idUsuario);
                    ResultSet rs = pstmt.executeQuery();
                    boolean hayDatos = false;
                    while (rs.next()) {
                        hayDatos = true;
                        String empresa = rs.getString("empresa");
                        String cargo = rs.getString("cargo");
                        String fechaInicio = rs.getString("fecha_inicio");
                        String fechaFin = rs.getString("fecha_fin");
                        boolean actual = rs.getBoolean("es_actual");
                        String sector = rs.getString("sector");
            %>
                        <div class="perfil-item">
                            <strong><%= cargo %></strong> en <%= empresa %>
                            <% if (actual) { %><span class="badge activo">Actual</span><% } %><br>
                            <small><%= fechaInicio %> - <%= fechaFin != null ? fechaFin : "Presente" %> | Sector: <%= sector != null ? sector : "No especificado" %></small>
                        </div>
            <%
                    }
                    if (!hayDatos) {
                        out.println("<p class='perfil-vacio'>No hay experiencia laboral registrada. <a href='editar_perfil.jsp' style='color:#6ee7b7;'>Agregar ahora</a></p>");
                    }
                } catch (Exception e) {
                    out.println("<p style='color:#fca5a5;'>Error: " + e.getMessage() + "</p>");
                }
            %>
        </div>
        
        <!-- Habilidades -->
        <div class="card">
            <h2 class="perfil-seccion-titulo">⚡ Habilidades</h2>
            <%
                try (PreparedStatement pstmt = conn.prepareStatement(
                        "SELECT ch.nombre_habilidad, ch.tipo, he.nivel_dominio " +
                        "FROM habilidad_egresado he JOIN catalogo_habilidad ch ON he.id_habilidad = ch.id_habilidad " +
                        "WHERE he.id_usuario = ?")) {
                    pstmt.setInt(1, idUsuario);
                    ResultSet rs = pstmt.executeQuery();
                    boolean hayDatos = false;
                    while (rs.next()) {
                        hayDatos = true;
                        String habilidad = rs.getString("nombre_habilidad");
                        String tipo = rs.getString("tipo");
                        int nivel = rs.getInt("nivel_dominio");
            %>
                        <span class="perfil-habilidad"><%= habilidad %> · <%= tipo %> · <%= nivel %>%</span>
            <%
                    }
                    if (!hayDatos) {
                        out.println("<p class='perfil-vacio'>No hay habilidades registradas. <a href='editar_perfil.jsp' style='color:#6ee7b7;'>Agregar ahora</a></p>");
                    }
                } catch (Exception e) {
                    out.println("<p style='color:#fca5a5;'>Error: " + e.getMessage() + "</p>");
                }
            %>
        </div>
    </div>
</body>
</html>
<%
    if (conn != null) {
        try { conn.close(); } catch (Exception e) { }
    }
%>