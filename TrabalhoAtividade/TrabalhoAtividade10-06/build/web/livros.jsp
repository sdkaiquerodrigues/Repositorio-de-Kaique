<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="model.Livro"%>
<%@page import="model.Usuario"%>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>Gerenciamento de Livros</title>
        <style>
            body {
                font-family: Arial, sans-serif;
                background-color: #f4f6f9;
                margin: 0;
                padding: 20px;
            }
            .nav {
                background: #2c3e50;
                padding: 15px;
                border-radius: 4px;
                margin-bottom: 20px;
                display: flex;
                justify-content: space-between;
                align-items: center;
            }
            .nav h3 {
                margin: 0;
                color: white;
            }
            .menu-links a {
                color: white;
                text-decoration: none;
                margin-right: 20px;
                font-weight: bold;
            }
            .menu-links a:hover {
                text-decoration: underline;
            }
            .btn-logout {
                color: #ef4444 !important;
            }
            .container {
                display: flex;
                gap: 20px;
            }
            .box-form {
                background: white;
                padding: 20px;
                border-radius: 6px;
                box-shadow: 0 2px 8px rgba(0,0,0,0.05);
                width: 35%;
                height: fit-content;
            }
            .box-lista {
                background: white;
                padding: 20px;
                border-radius: 6px;
                box-shadow: 0 2px 8px rgba(0,0,0,0.05);
                width: 65%;
            }
            h2 {
                color: #2c3e50;
                margin-top: 0;
                border-bottom: 2px solid #ecf0f1;
                padding-bottom: 10px;
            }
            .form-group {
                margin-bottom: 12px;
            }
            label {
                display: block;
                margin-bottom: 4px;
                font-weight: bold;
                color: #444;
            }
            input, select {
                width: 100%;
                padding: 8px;
                border: 1px solid #ddd;
                border-radius: 4px;
                box-sizing: border-box;
            }
            .btn-salvar {
                background: #2ecc71;
                color: white;
                border: none;
                padding: 10px 15px;
                font-weight: bold;
                border-radius: 4px;
                cursor: pointer;
                width: 100%;
                margin-top: 10px;
            }
            .btn-salvar:hover {
                background: #27ae60;
            }
            table {
                width: 100%;
                border-collapse: collapse;
                margin-top: 15px;
            }
            th, td {
                padding: 10px;
                text-align: left;
                border-bottom: 1px solid #eee;
            }
            th {
                background-color: #34495e;
                color: white;
            }
            tr:hover {
                background-color: #f9f9f9;
            }
            .btn-edit {
                color: #3498db;
                text-decoration: none;
                margin-right: 10px;
                font-weight: bold;
            }
            .btn-del {
                color: #e74c3c;
                text-decoration: none;
                font-weight: bold;
            }
            .error-msg {
                background: #fde8e7;
                color: #e74c3c;
                padding: 10px;
                border-radius: 4px;
                margin-bottom: 15px;
                font-size: 14px;
            }
        </style>
    </head>
    <body>

        <%
            // Login Obrigatório de segurança
            if (session.getAttribute("usuarioLogado") == null) {
                response.sendRedirect("login.jsp");
                return;
            }
            Usuario logado = (Usuario) session.getAttribute("usuarioLogado");
            Livro editando = (Livro) request.getAttribute("livroEditar");
        %>

        <div class="nav">
            <h3>Biblioteca - Logado como: <%= logado.getNome()%></h3>
            <div class="menu-links">
                <% if ("admin@biblioteca.com".equals(logado.getEmail())) { %>
                <a href="UsuarioController?action=listar">Usuários</a>
                <% } %>
                <a href="LivroController?action=listar" style="color: #3498db;">Livros</a>
                <a href="EmprestimoController?action=listar">Empréstimos</a>
                <a href="UsuarioController?action=logout" class="btn-logout">Sair</a>
            </div>
        </div>

        <% if (request.getAttribute("erro") != null) {%>
        <div class="error-msg"><%= request.getAttribute("erro")%></div>
        <% } %>

        <div class="container">
            <div class="box-form">
                <% if ("admin@biblioteca.com".equals(logado.getEmail())) { %>
                <div class="box-form">
                </div>
                <% } else { %>
                <div class="box-form">
                    <h2>Bem-vindo!</h2>
                    <p>Você está no modo de leitura. Use a tabela ao lado para consultar a disponibilidade dos livros no acervo.</p>
                </div>
                <% } %>
            </div>

            <div class="box-lista">
                <h2>Livros no Acervo</h2>
                <table>
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Título</th>
                            <th>Autor</th>
                            <th>Qtd</th>
                            <th>Classificação</th>
                            <th>Categoria</th>
                                <% if ("admin@biblioteca.com".equals(logado.getEmail())) { %>
                            <th>Ações</th>
                                <% } %>

                        </tr>
                    </thead>
                    <tbody>
                        <%
                            List<Livro> lista = (List<Livro>) request.getAttribute("listaLivros");
                            if (lista != null) {
                                for (Livro l : lista) {
                        %>
                        <tr>
                            <td><%= l.getIdLivro()%></td>
                            <td><strong><%= l.getNome()%></strong></td>
                            <td><%= l.getAutor()%></td>
                            <td style="color: <%= l.getQuantidade() == 0 ? "#e74c3c" : "#2c3e50"%>; font-weight: bold;">
                                <%= l.getQuantidade()%>
                            </td>
                            <td><span style="background: #eee; padding: 2px 6px; border-radius: 4px;"><%= l.getFaixaEtaria()%></span></td>
                            <td><%= (l.getCategoria() != null) ? l.getCategoria() : "-"%></td>

                            <% if ("admin@biblioteca.com".equals(logado.getEmail())) {%>
                            <td>
                                <a href="LivroController?action=editar&id=<%= l.getIdLivro()%>" class="btn-edit">Editar</a>
                                <a href="LivroController?action=excluir&id=<%= l.getIdLivro()%>" class="btn-del" onclick="return confirm('Excluir este livro permanentemente?')">Excluir</a>
                            </td>
                            <% } %>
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