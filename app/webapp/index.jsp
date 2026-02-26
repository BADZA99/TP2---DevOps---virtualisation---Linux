<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*" %>
<!DOCTYPE html>
<html>
<head>
    <title>TP2 DevOps - Application avec MySQL</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 40px; background: #f5f5f5; }
        .container { background: white; padding: 30px; border-radius: 10px; max-width: 700px; margin: auto; box-shadow: 0 2px 10px rgba(0,0,0,0.1); }
        h1 { color: #2c3e50; }
        table { width: 100%; border-collapse: collapse; margin: 20px 0; }
        th, td { padding: 12px; text-align: left; border-bottom: 1px solid #ddd; }
        th { background-color: #3498db; color: white; }
        .success { color: green; }
        .error { color: red; }
    </style>
</head>
<body>
    <div class="container">
        <h1>TP2 DevOps - Application Web + MySQL</h1>
        
        <h2> Données depuis MySQL (srv-db)</h2>
        
        <%
        // Configuration de connexion à MySQL sur srv-db
        String dbUrl = "jdbc:mysql://192.168.56.21:3306/appdb";
        String dbUser = "appuser";
        String dbPassword = "apppassword";
        
        Connection conn = null;
        Statement stmt = null;
        ResultSet rs = null;
        
        try {
            // Chargement du driver
            Class.forName("com.mysql.cj.jdbc.Driver");
            
            // Connexion
            conn = DriverManager.getConnection(dbUrl, dbUser, dbPassword);
            out.println("<p class='success'>Connexion à MySQL réussie!</p>");
            
            // Requête
            stmt = conn.createStatement();
            rs = stmt.executeQuery("SELECT * FROM messages ORDER BY created_at DESC");
        %>
        
        <table>
            <tr>
                <th>ID</th>
                <th>Message</th>
                <th>Date de création</th>
            </tr>
            <% while(rs.next()) { %>
            <tr>
                <td><%= rs.getInt("id") %></td>
                <td><%= rs.getString("message") %></td>
                <td><%= rs.getTimestamp("created_at") %></td>
            </tr>
            <% } %>
        </table>
        
        <%
        } catch(Exception e) {
            out.println("<p class='error'>Erreur: " + e.getMessage() + "</p>");
        } finally {
            if(rs != null) try { rs.close(); } catch(Exception e) {}
            if(stmt != null) try { stmt.close(); } catch(Exception e) {}
            if(conn != null) try { conn.close(); } catch(Exception e) {}
        }
        %>
        
        <hr>
        <p><strong>Serveur App:</strong> srv-app (192.168.56.20)</p>
        <p><strong>Serveur DB:</strong> srv-db (192.168.56.21)</p>
        <p><strong>Date:</strong> <%= new java.util.Date() %></p>
    </div>
</body>
</html>
