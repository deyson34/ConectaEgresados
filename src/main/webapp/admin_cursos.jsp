<%-- 
    Document   : admin_cursos
    Created on : 25 set. 2026, 11:47:43 p. m.
    Author     : Usuario
--%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="com.conectaegresados.model.Usuario"%>
<%@page import="java.sql.*"%>
<%@page import="com.conectaegresados.dao.DatabaseConnection"%>
<%
    Usuario usuario = (Usuario) session.getAttribute("usuarioLogueado");
    if (usuario == null || usuario.getIdRol() != 1) {
        response.sendRedirect("dashboard.jsp");
        return;
    }
    
    // Recuperar mensajes de sesión (como lo hace tu Servlet)
    String mensaje = (String) session.getAttribute("mensaje");
    String mensajeError = (String) session.getAttribute("mensaje_error");
    // Limpiar para que no se quede al refrescar
    if (mensaje != null) session.removeAttribute("mensaje");
    if (mensajeError != null) session.removeAttribute("mensaje_error");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Gestionar Cursos - ConectaEgresados</title>
    <%@ include file="includes/bootstrap-head.jspf" %>
    
    <style>
        .curso-form-card { margin-bottom: 30px; }
        .curso-form-row { display: grid; grid-template-columns: 1fr 1fr; gap: 15px; }
        @media (max-width: 768px) {
            .curso-form-row { grid-template-columns: 1fr; }
        }
        .curso-table { width: 100%; border-collapse: collapse; margin-top: 20px; }
        .curso-table th, .curso-table td { padding: 12px 15px; text-align: left; border-bottom: 1px solid rgba(255,255,255,0.08); }
        .curso-table th { background: rgba(16,185,129,0.2); color: #6ee7b7; font-weight: 600; }
        .curso-table tr:hover { background: rgba(255,255,255,0.02); }
        .curso-table td { color: #e2e8f0; }
        .btn-guardar { background: #10b981; color: #052e26; padding: 10px 24px; border-radius: 999px; font-weight: 600; border: none; cursor: pointer; transition: all 0.2s; }
        .btn-guardar:hover { background: #d1fae5; transform: translateY(-1px); }
        .btn-eliminar { background: rgba(239,68,68,0.15); color: #fca5a5; padding: 6px 14px; border-radius: 999px; font-size: 13px; text-decoration: none; border: none; cursor: pointer; transition: all 0.2s; }
        .btn-eliminar:hover { background: rgba(239,68,68,0.25); color: #fecaca; }
        .btn-volver { color: #94a3b8; text-decoration: none; display: inline-block; margin-bottom: 20px; }
        .btn-volver:hover { color: #6ee7b7; }
        .estado-activo { color: #6ee7b7; font-weight: 600; }
        .estado-inactivo { color: #fca5a5; font-weight: 600; }
        .form-input { background: rgba(255,255,255,0.08); border: 1px solid rgba(255,255,255,0.15); color: #fff; border-radius: 8px; padding: 10px 14px; width: 100%; box-sizing: border-box; }
        .form-input:focus { outline: none; border-color: #10b981; }
        .form-label { color: #cbd5e1; font-size: 14px; margin-bottom: 6px; display: block; }
        .alert { padding:14px 18px; border-radius:8px; margin-bottom:25px; }
        .alert.success { background:rgba(16,185,129,0.15); color:#6ee7b7; border:1px solid rgba(52,211,153,0.3); }
        .alert.error { background:rgba(239,68,68,0.15); color:#fca5a5; border:1px solid rgba(248,113,113,0.3); }
    </style>
</head>
<body class="body">
    <jsp:include page="sidebar.jsp" />
    
    <div class="content" style="max-width: 1100px;">
        <a href="dashboard.jsp" class="btn-volver">← Volver al Inicio</a>
        
        <div class="dir-greeting">📚 Administración</div>
        <h1 class="dir-titulo">Gestionar Cursos</h1>
        <p style="color:#cbd5e1; margin-bottom:25px; font-size:15px;">Crea y administra los cursos de capacitación</p>
        
        <% if (mensaje != null) { %>
            <div class="alert success"><%= mensaje %></div>
        <% } %>
        <% if (mensajeError != null) { %>
            <div class="alert error"><%= mensajeError %></div>
        <% } %>
        
        <!-- Formulario Crear Curso -->
        <div class="card curso-form-card">
            <h3 style="color:#34d399; margin-bottom:20px; font-size:18px; font-weight:700;">➕ Crear Nuevo Curso</h3>
            <form action="gestionar_curso" method="POST">
                <input type="hidden" name="accion" value="crear">
                
                <div class="curso-form-row">
                    <div class="form-group">
                        <label class="form-label">Título:</label>
                        <input type="text" name="titulo" required class="form-input" placeholder="Nombre del curso">
                    </div>
                    <div class="form-group">
                        <label class="form-label">Instructor:</label>
                        <input type="text" name="instructor" class="form-input" placeholder="Nombre del instructor">
                    </div>
                </div>
                
                <div class="curso-form-row">
                    <div class="form-group">
                        <label class="form-label">Duración (horas):</label>
                        <input type="number" name="duracion" required class="form-input" min="1">
                    </div>
                    <div class="form-group">
                        <label class="form-label">Cupo máximo:</label>
                        <input type="number" name="cupo" value="50" class="form-input" min="1">
                    </div>
                </div>
                
                <div class="curso-form-row">
                    <div class="form-group">
                        <label class="form-label">Fecha de inicio:</label>
                        <input type="date" name="fecha_inicio" required class="form-input">
                    </div>
                    <div class="form-group">
                        <label class="form-label">Fecha de fin:</label>
                        <input type="date" name="fecha_fin" required class="form-input">
                    </div>
                </div>
                
                <div class="form-group" style="margin-top:10px;">
                    <label class="form-label">Descripción:</label>
                    <textarea name="descripcion" rows="3" class="form-input" placeholder="Breve descripción del contenido del curso..."></textarea>
                </div>
                
                <button type="submit" class="btn-guardar" style="margin-top:15px;">💾 Crear Curso</button>
            </form>
        </div>
        
        <!-- Lista de Cursos -->
        <div class="card">
            <h3 style="color:#34d399; margin-bottom:15px; font-size:18px; font-weight:700;">📋 Cursos Registrados</h3>
            <table class="curso-table">
                <thead>
                    <tr>
                        <th>Título</th>
                        <th>Instructor</th>
                        <th>Fechas</th>
                        <th>Estado</th>
                        <th>Acciones</th>
                    </tr>
                </thead>
                <tbody>
                <%
                    try (Connection conn = DatabaseConnection.getConnection();
                         Statement stmt = conn.createStatement();
                         ResultSet rs = stmt.executeQuery(
                            "SELECT * FROM curso ORDER BY fecha_inicio DESC LIMIT 20")) {
                        
                        boolean hay = false;
                        while (rs.next()) {
                            hay = true;
                            int id = rs.getInt("id_curso");
                            String titulo = rs.getString("titulo");
                            String instructor = rs.getString("instructor");
                            String fechaIni = rs.getString("fecha_inicio");
                            String fechaFin = rs.getString("fecha_fin");
                            String estado = rs.getString("estado");
                %>
                    <tr>
                        <td><strong style="color:#fff;"><%= titulo %></strong></td>
                        <td><%= instructor != null ? instructor : "—" %></td>
                        <td><%= fechaIni %> al <%= fechaFin %></td>
                        <td class="<%= "activo".equals(estado) ? "estado-activo" : "estado-inactivo" %>">
                            <%= estado != null ? estado : "activo" %>
                        </td>
                        <td>
                            <form action="gestionar_curso" method="POST"
                                  onsubmit="return confirm('¿Seguro que quieres eliminar este curso?')">
                                <input type="hidden" name="accion" value="eliminar">
                                <input type="hidden" name="id" value="<%= id %>">
                                <button type="submit" class="btn-eliminar">Eliminar</button>
                            </form>
                        </td>
                    </tr>
                <%
                        }
                        if (!hay) {
                            out.println("<tr><td colspan='5' style='text-align:center; color:#94a3b8; padding:25px;'>No hay cursos creados aún. ¡Crea el primero arriba! ✨</td></tr>");
                        }
                    } catch (Exception e) {
                        out.println("<tr><td colspan='5' style='color:#fca5a5; text-align:center; padding:20px;'>❌ Error: " + e.getMessage() + "</td></tr>");
                    }
                %>
                </tbody>
            </table>
        </div>
    </div>
</body>
</html>