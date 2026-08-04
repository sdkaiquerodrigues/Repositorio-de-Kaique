<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="model.Usuario"%>
<%
    // 1. Segurança Básica: Bloqueia acesso sem login obrigatório
    if (session.getAttribute("usuarioLogado") == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    Usuario logado = (Usuario) session.getAttribute("usuarioLogado");

    // 2. Trava Máster: Se NÃO for o admin, expulsa da tela imediatamente
    if (!"admin@biblioteca.com".equals(logado.getEmail())) {
        response.sendRedirect("LivroController?action=listar");
        return; 
    }

    Usuario editando = (Usuario) request.getAttribute("usuarioEditar");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Gerenciamento de Usuários</title>
    <style>
        body { font-family: Arial, sans-serif; background-color: #f4f6f9; margin: 0; padding: 20px; }
        .nav { background: #2c3e50; padding: 15px; border-radius: 4px; margin-bottom: 20px; display: flex; justify-content: space-between; align-items: center; }
        .nav h3 { margin: 0; color: white; }
        .menu-links a { color: white; text-decoration: none; margin-right: 20px; font-weight: bold; }
        .menu-links a:hover { text-decoration: underline; }
        .btn-logout { color: #ef4444 !important; text-decoration: none; font-weight: bold; }
        .container { display: flex; gap: 20px; }
        .box-form { background: white; padding: 20px; border-radius: 6px; box-shadow: 0 2px 8px rgba(0,0,0,0.05); width: 35%; height: fit-content; }
        .box-lista { background: white; padding: 20px; border-radius: 6px; box-shadow: 0 2px 8px rgba(0,0,0,0.05); width: 65%; }
        h2 { color: #2c3e50; margin-top: 0; border-bottom: 2px solid #ecf0f1; padding-bottom: 10px; }
        .form-group { margin-bottom: 12px; }
        label { display: block; margin-bottom: 4px; font-weight: bold; color: #444; }
        input, select { width: 100%; padding: 8px; border: 1px solid #ddd; border-radius: 4px; box-sizing: border-box; }
        .btn-salvar { background: #2ecc71; color: white; border: none; padding: 10px 15px; font-weight: bold; border-radius: 4px; cursor: pointer; width: 100%; margin-top: 10px; }
        .btn-salvar:hover { background: #27ae60; }
        table { width: 100%; border-collapse: collapse; margin-top: 15px; }
        th, td { padding: 10px; text-align: left; border-bottom: 1px solid #eee; }
        th { background-color: #34495e; color: white; }
        tr:hover { background-color: #f9f9f9; }
        .btn-edit { color: #3498db; text-decoration: none; margin-right: 10px; font-weight: bold; }
        .btn-del { color: #e74c3c; text-decoration: none; font-weight: bold; }
        .error-msg { background: #fde8e7; color: #e74c3c; padding: 10px; border-radius: 4px; margin-bottom: 15px; font-size: 14px; }
    </style>
</head>
<body>

    <div class="nav">
        <h3>Biblioteca - Logado como: <%= logado.getNome() %></h3>
        <div class="menu-links">
            <a href="UsuarioController?action=listar" style="color: #3498db;">Usuários</a>
            <a href="LivroController?action=listar">Livros</a>
            <a href="EmprestimoController?action=listar">Empréstimos</a>
            <a href="UsuarioController?action=logout" class="btn-logout">Sair</a>
        </div>
    </div>

    <% if (request.getAttribute("erro") != null) { %>
        <div class="error-msg"><%= request.getAttribute("erro") %></div>
    <% } %>

    <div class="container">
        <div class="box-form">
            <h2><%= (editando != null) ? "Editar Usuário" : "Novo Usuário" %></h2>
            <form action="UsuarioController?action=salvar" method="POST">
                
                <input type="hidden" name="id_usuario" value="<%= (editando != null) ? editando.getIdUsuario() : "" %>">

                <div class="form-group">
                    <label>Nome Completo:</label>
                    <input type="text" name="nome" value="<%= (editando != null) ? editando.getNome() : "" %>" required>
                </div>

                <div class="form-group">
                    <label>Data de Nascimento:</label>
                    <input type="date" name="data_nascimento" value="<%= (editando != null) ? editando.getDataNascimento() : "" %>" required>
                </div>

                <div class="form-group">
                    <label>E-mail (Opcional):</label>
                    <input type="email" name="email" value="<%= (editando != null) ? (editando.getEmail() != null ? editando.getEmail() : "") : "" %>">
                </div>

                <div class="form-group">
                    <label>Senha:</label>
                    <input type="password" name="senha" value="<%= (editando != null) ? editando.getSenha() : "" %>" required>
                </div>

                <div class="form-group">
                    <label>Status:</label>
                    <select name="status">
                        <option value="Ativo" <%= (editando != null && "Ativo".equals(editando.getStatus())) ? "selected" : "" %>>Ativo</option>
                        <option value="Inativo" <%= (editando != null && "Inativo".equals(editando.getStatus())) ? "selected" : "" %>>Inativo</option>
                    </select>
                </div>

                <button type="submit" class="btn-salvar">Salvar Dados</button>
                <% if (editando != null) { %>
                    <a href="UsuarioController?action=listar" style="display:block; text-align:center; margin-top:10px; color:#7f8c8d; text-decoration:none;">Cancelar Edição</a>
                <% } %>
            </form>
        </div>

        <div class="box-lista">
            <h2>Usuários Cadastrados</h2>
            <table>
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Nome</th>
                        <th>E-mail</th>
                        <th>Nascimento</th>
                        <th>Status</th>
                        <th>Ações</th>
                    </tr>
                </thead>
                <tbody>
                    <%
                        List<Usuario> lista = (List<Usuario>) request.getAttribute("listaUsuarios");
                        if (lista != null) {
                            for (Usuario u : lista) {
                        %>
                        <tr>
                            <td><%= u.getIdUsuario() %></td>
                            <td><%= u.getNome() %></td>
                            <td><%= (u.getEmail() != null) ? u.getEmail() : "-" %></td>
                            <td><%= u.getDataNascimento() %></td>
                            <td style="color: <%= "Ativo".equals(u.getStatus()) ? "#2ecc71" : "#e74c3c" %>; font-weight:bold;"><%= u.getStatus() %></td>
                            <td>
                                <a href="UsuarioController?action=editar&id=<%= u.getIdUsuario() %>" class="btn-edit">Editar</a>
                                <a href="UsuarioController?action=excluir&id=<%= u.getIdUsuario() %>" class="btn-del" onclick="return confirm('Tem certeza que deseja excluir?')">Excluir</a>
                            </td>
                        </tr>
                        <% 
                                }
                            }
                        %>
                </tbody>
            </table>
        </div>
    </div>

</body>
</html>