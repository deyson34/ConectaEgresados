package com.conectaegresados.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

public class CatalogoDAO {

    private static final String CURSO_COLUMNS = "id_curso, titulo, descripcion, instructor, "
            + "duracion_horas, cupo_maximo, fecha_inicio, fecha_fin, estado";

    public List<Map<String, Object>> obtenerCursos() throws SQLException {
        String sql = "SELECT " + CURSO_COLUMNS + " "
                + "FROM curso WHERE estado = 'activo' ORDER BY fecha_inicio";
        List<Map<String, Object>> cursos = new ArrayList<>();

        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            try (ResultSet result = statement.executeQuery()) {
                while (result.next()) {
                    cursos.add(mapearCurso(result));
                }
            }
        }
        return cursos;
    }

    public Map<String, Object> obtenerCurso(int idCurso, boolean incluirInactivos) throws SQLException {
        String sql = "SELECT " + CURSO_COLUMNS + " FROM curso WHERE id_curso = ?"
                + (incluirInactivos ? "" : " AND estado = 'activo'");
        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, idCurso);
            try (ResultSet result = statement.executeQuery()) {
                return result.next() ? mapearCurso(result) : null;
            }
        }
    }

    public int crearCurso(String titulo, String descripcion, String instructor, int duracionHoras,
            int cupoMaximo, String fechaInicio, String fechaFin) throws SQLException {
        String sql = "INSERT INTO curso (titulo, descripcion, instructor, duracion_horas, "
                + "cupo_maximo, fecha_inicio, fecha_fin, estado) VALUES (?, ?, ?, ?, ?, ?, ?, 'activo')";
        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql, PreparedStatement.RETURN_GENERATED_KEYS)) {
            statement.setString(1, titulo);
            statement.setString(2, descripcion);
            statement.setString(3, instructor);
            statement.setInt(4, duracionHoras);
            statement.setInt(5, cupoMaximo);
            statement.setString(6, fechaInicio);
            statement.setString(7, fechaFin);
            statement.executeUpdate();
            try (ResultSet keys = statement.getGeneratedKeys()) {
                if (!keys.next()) {
                    throw new SQLException("No se obtuvo el identificador del curso creado.");
                }
                return keys.getInt(1);
            }
        }
    }

    public boolean actualizarCurso(int idCurso, String titulo, String descripcion, String instructor,
            int duracionHoras, int cupoMaximo, String fechaInicio, String fechaFin) throws SQLException {
        String sql = "UPDATE curso SET titulo = ?, descripcion = ?, instructor = ?, duracion_horas = ?, "
                + "cupo_maximo = ?, fecha_inicio = ?, fecha_fin = ? WHERE id_curso = ?";
        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setString(1, titulo);
            statement.setString(2, descripcion);
            statement.setString(3, instructor);
            statement.setInt(4, duracionHoras);
            statement.setInt(5, cupoMaximo);
            statement.setString(6, fechaInicio);
            statement.setString(7, fechaFin);
            statement.setInt(8, idCurso);
            int filasActualizadas = statement.executeUpdate();
            return filasActualizadas > 0 || existeCurso(connection, idCurso);
        }
    }

    public boolean eliminarCurso(int idCurso) throws SQLException {
        String sql = "DELETE FROM curso WHERE id_curso = ?";
        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql)) {
            statement.setInt(1, idCurso);
            return statement.executeUpdate() > 0;
        }
    }

    private boolean existeCurso(Connection connection, int idCurso) throws SQLException {
        try (PreparedStatement statement = connection.prepareStatement(
                "SELECT 1 FROM curso WHERE id_curso = ?")) {
            statement.setInt(1, idCurso);
            try (ResultSet result = statement.executeQuery()) {
                return result.next();
            }
        }
    }

    private Map<String, Object> mapearCurso(ResultSet result) throws SQLException {
        Map<String, Object> curso = new LinkedHashMap<>();
        curso.put("idCurso", result.getInt("id_curso"));
        curso.put("titulo", result.getString("titulo"));
        curso.put("descripcion", result.getString("descripcion"));
        curso.put("instructor", result.getString("instructor"));
        curso.put("duracionHoras", result.getInt("duracion_horas"));
        curso.put("cupoMaximo", result.getInt("cupo_maximo"));
        curso.put("fechaInicio", result.getString("fecha_inicio"));
        curso.put("fechaFin", result.getString("fecha_fin"));
        curso.put("estado", result.getString("estado"));
        return curso;
    }
}
