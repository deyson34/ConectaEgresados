<%-- 
    Document   : ofertas
    Created on : 25 set. 2026, 10:09:49 p. m.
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
    boolean esAdmin = (usuario.getIdRol() == 1);
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Ofertas Laborales - ConectaEgresados</title>
    <%@ include file="includes/bootstrap-head.jspf" %>
    
    <style>
        .oferta-card { border-left: 4px solid #f59e0b; }
        .oferta-titulo { color: #ffffff; font-size: 18px; font-weight: 700; margin-bottom: 10px; }
        .oferta-descripcion { color: #cbd5e1; font-size: 14px; margin-bottom: 12px; line-height: 1.5; }
        .oferta-vacio { text-align: center; color: #94a3b8; padding: 40px 20px; font-size: 15px; }
        .btn-postular { background: #f59e0b; color: #052e26; padding: 8px 20px; border-radius: 999px; font-size: 14px; font-weight: 600; text-decoration: none; display: inline-block; border: none; cursor: pointer; transition: background 0.2s, transform 0.2s; }
        .btn-postular:hover { background: #fcd34d; transform: translateY(-1px); text-decoration: none; color: #052e26; }
        .btn-detalle { background: rgba(255,255,255,0.1); color: #ffffff; padding: 8px 20px; border-radius: 999px; font-size: 14px; font-weight: 600; text-decoration: none; display: inline-block; border: 1px solid rgba(255,255,255,0.2); margin-right: 10px; transition: background 0.2s; }
        .btn-detalle:hover { background: rgba(255,255,255,0.2); text-decoration: none; color: #ffffff; }
        .oferta-badge { background: rgba(245,158,11,0.15); color: #fcd34d; padding: 5px 12px; border-radius: 999px; font-size: 12px; margin-right: 6px; display: inline-block; margin-bottom: 6px; }
        .oferta-badge.activa { background: rgba(16,185,129,0.15); color: #6ee7b7; }
    </style>
</head>
<body class="body">
    <jsp:include page="sidebar.jsp" />
    
    <div class="content" style="max-width: 1000px;">
        <div class="dir-greeting">💼 Oportunidades</div>
        <h1 class="dir-titulo">Ofertas Laborales Disponibles</h1>
        <p style="color:#cbd5e1; margin-bottom:25px; font-size:15px;">Encuentra oportunidades laborales de empresas aliadas</p>
        
        <%
            try (Connection conn = DatabaseConnection.getConnection();
                 Statement stmt = conn.createStatement();
                 ResultSet rs = stmt.executeQuery(
                    "SELECT * FROM oferta_laboral WHERE activa = 1 ORDER BY fecha_publicacion DESC")) {
                
                boolean hayOfertas = false;
                while (rs.next()) {
                    hayOfertas = true;
                    int idOferta = rs.getInt("id_oferta");
                    String titulo = rs.getString("titulo");
                    String empresa = rs.getString("empresa");
                    String descripcion = rs.getString("descripcion");
                    String rangoSalarial = rs.getString("rango_salarial");
                    String modalidad = rs.getString("modalidad");
                    String sector = rs.getString("sector");
                    String lugar = rs.getString("lugar");
                    String fechaCierre = rs.getString("fecha_cierre");
        %>
                    <div class="card oferta-card">
                        <h3 class="oferta-titulo"><%= titulo %> - <%= empresa %></h3>
                        <p class="oferta-descripcion">
                            <strong style="color:#94a3b8;">Descripción:</strong> 
                            <%= descripcion != null && descripcion.length() > 150 ? descripcion.substring(0, 150) + "..." : descripcion %>
                        </p>
                        <div>
                            <span class="oferta-badge">💰 <%= rangoSalarial != null ? rangoSalarial : "No especificado" %></span>
                            <span class="oferta-badge">📍 <%= modalidad != null ? modalidad : "Presencial" %></span>
                            <span class="oferta-badge">🏢 <%= sector != null ? sector : "General" %></span>
                            <span class="oferta-badge">🌆 <%= lugar != null ? lugar : "No especificado" %></span>
                            <span class="oferta-badge activa">📅 Cierre: <%= fechaCierre != null ? fechaCierre : "Sin fecha" %></span>
                        </div>
                        <br>
                        <a href="oferta_detalle.jsp?id=<%= idOferta %>" class="btn-detalle">📖 Ver Detalle</a>
                        <% if (!esAdmin) { %>
                            <a href="postular?id_oferta=<%= idOferta %>" class="btn-postular">📨 Postularme</a>
                        <% } %>
                    </div>
        <%
                }
                if (!hayOfertas) {
                    out.println("<div class='card oferta-vacio'>No hay ofertas laborales disponibles en este momento. Vuelve pronto ✨</div>");
                }
            } catch (Exception e) {
                out.println("<div class='card oferta-vacio' style='color:#fca5a5;'>❌ Error: " + e.getMessage() + "</div>");
            }
        %>
    </div>
</body>
</html>