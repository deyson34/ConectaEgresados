<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="com.conectaegresados.model.Usuario"%>
<%
    Usuario usuario = (Usuario) session.getAttribute("usuarioLogueado");
    if (usuario == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    if (usuario.getIdRol() != 1) {
        response.sendRedirect("dashboard.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>API REST - ConectaEgresados</title>
    <link rel="stylesheet" href="https://unpkg.com/swagger-ui-dist@5.18.2/swagger-ui.css">
    <style>
        body {
            margin: 0;
            background: #f4f7f6;
        }

        .page-header {
            padding: 18px 24px;
            background: #064e3b;
            color: #fff;
        }

        .page-header h1 {
            margin: 0;
            font-size: 1.35rem;
        }

        .page-header p {
            margin: 6px 0 0;
            color: #d1fae5;
        }

        .page-header a {
            color: #fff;
        }

        #swagger-ui {
            max-width: 1200px;
            margin: 20px auto;
            padding: 0 16px;
        }
    </style>
</head>
<body>
    <header class="page-header">
        <h1>API REST de ConectaEgresados</h1>
        <p>Explora y prueba los endpoints de cursos. <a href="login.jsp">Inicia sesión</a> antes de probarlos. <a href="dashboard.jsp">Volver al sistema</a></p>
    </header>
    <main id="swagger-ui"></main>

    <script src="https://unpkg.com/swagger-ui-dist@5.18.2/swagger-ui-bundle.js"></script>
    <script src="https://unpkg.com/swagger-ui-dist@5.18.2/swagger-ui-standalone-preset.js"></script>
    <script>
        window.addEventListener("load", function () {
            const apiDefinition = {
                openapi: "3.0.3",
                info: {
                    title: "API de cursos",
                    version: "1.0.0"
                },
                servers: [{ url: new URL(".", window.location.href).toString() }],
                paths: {
                    "/api/v1/health": {
                        get: {
                            summary: "Comprobar la conexión",
                            responses: { "200": { description: "API disponible" } }
                        }
                    },
                    "/api/v1/cursos": {
                        get: {
                            summary: "Listar cursos activos",
                            responses: { "200": { description: "Lista de cursos" } }
                        },
                        post: {
                            summary: "Crear un curso (administrador)",
                            requestBody: {
                                required: true,
                                content: {
                                    "application/json": {
                                        schema: { $ref: "#/components/schemas/CursoInput" },
                                        example: {
                                            titulo: "Introducción a Java",
                                            descripcion: "Fundamentos de Java",
                                            instructor: "Ana Pérez",
                                            duracionHoras: 20,
                                            cupoMaximo: 30,
                                            fechaInicio: "2026-09-01",
                                            fechaFin: "2026-09-30"
                                        }
                                    }
                                }
                            },
                            responses: {
                                "201": { description: "Curso creado" },
                                "401": { description: "Inicia sesión" },
                                "403": { description: "Se requiere rol de administrador" }
                            }
                        }
                    },
                    "/api/v1/cursos/{id}": {
                        parameters: [{
                            name: "id",
                            in: "path",
                            required: true,
                            schema: { type: "integer", minimum: 1 }
                        }],
                        get: {
                            summary: "Consultar un curso",
                            responses: {
                                "200": { description: "Curso encontrado" },
                                "404": { description: "Curso no encontrado" }
                            }
                        },
                        put: {
                            summary: "Actualizar un curso (administrador)",
                            requestBody: {
                                required: true,
                                content: {
                                    "application/json": {
                                        schema: { $ref: "#/components/schemas/CursoInput" }
                                    }
                                }
                            },
                            responses: {
                                "200": { description: "Curso actualizado" },
                                "401": { description: "Inicia sesión" },
                                "403": { description: "Se requiere rol de administrador" },
                                "404": { description: "Curso no encontrado" }
                            }
                        },
                        delete: {
                            summary: "Eliminar un curso (administrador)",
                            responses: {
                                "204": { description: "Curso eliminado" },
                                "401": { description: "Inicia sesión" },
                                "403": { description: "Se requiere rol de administrador" },
                                "404": { description: "Curso no encontrado" }
                            }
                        }
                    }
                },
                components: {
                    schemas: {
                        CursoInput: {
                            type: "object",
                            required: ["titulo", "duracionHoras", "fechaInicio", "fechaFin"],
                            properties: {
                                titulo: { type: "string" },
                                descripcion: { type: "string", nullable: true },
                                instructor: { type: "string", nullable: true },
                                duracionHoras: { type: "integer", minimum: 1 },
                                cupoMaximo: { type: "integer", minimum: 1, default: 50 },
                                fechaInicio: { type: "string", format: "date" },
                                fechaFin: { type: "string", format: "date" }
                            }
                        }
                    }
                }
            };

            SwaggerUIBundle({
                spec: apiDefinition,
                dom_id: "#swagger-ui",
                deepLinking: true,
                displayRequestDuration: true,
                filter: true,
                tryItOutEnabled: true,
                withCredentials: true,
                presets: [
                    SwaggerUIBundle.presets.apis,
                    SwaggerUIStandalonePreset
                ],
                layout: "StandaloneLayout"
            });
        });
    </script>
</body>
</html>
