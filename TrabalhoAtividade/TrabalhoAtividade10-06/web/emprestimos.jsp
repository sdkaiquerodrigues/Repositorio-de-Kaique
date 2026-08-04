<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="model.Emprestimo"%>
<%@page import="model.Usuario"%>
<%@page import="model.Livro"%>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>Gerenciamento de Empréstimos</title>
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
                text-decoration: none;
                font-weight: bold;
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
                width: 30%;
                height: fit-content;
            }
            .box-lista {
                background: white;
                padding: 20px;
                border-radius: 6px;
                box-shadow: 0 2px 8px rgba(0,0,0,0.05);
                width: 70%;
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
                font-size: 14px;
            }
            th {
                background-color: #34495e;
                color: white;
            }
            tr:hover {
                background-color: #f9f9f9;
            }
            .status-ativo {
                color: #2ecc71;
                font-weight: bold;
            }
            .status-dev {
                color: #7f8c8d;
                font-weight: bold;
            }
            .btn-action {
                background: #3498db;
                color: white;
                padding: 5px 10px;
                text-decoration: none;
                border-radius: 4px;
                font-weight: bold;
                font-size: 12px;
            }
            .btn-action:hover {
                background: #2980b9;
            }
        </style>
    </head>
    <body>

        <%
            if (session.getAttribute("usuarioLogado") == null) {
                response.sendRedirect("login.jsp");
                return;
            }
            Usuario logado = (Usuario) session.getAttribute("usuarioLogado");
        %>

        <div class="nav">
            <h3>Biblioteca - Logado como: <%= logado.getNome()%></h3>
            <div class="menu-links">
                <% if ("admin@biblioteca.com".equals(logado.getEmail())) { %>
                <a href="UsuarioController?action=listar">Usuários</a>
                <% } %>
                <a href="LivroController?action=listar">Livros</a>
                <a href="EmprestimoController?action=listar" style="color: #3498db;">Empréstimos</a>
                <a href="UsuarioController?action=logout" class="btn-logout">Sair</a>
            </div>
        </div>

        <div class="container">
            <div class="box-form">
                <h2>Novo Empréstimo</h2>
                <form action="EmprestimoController?action=salvar" method="POST">

                    <div class="form-group">
                        <label>Selecione o Usuário:</label>
                        <select name="id_usuario" required>
                            <%
                                List<Usuario> usuarios = (List<Usuario>) request.getAttribute("listaUsuarios");
                                if (usuarios != null) {
                                    for (Usuario u : usuarios) {
                                        if ("Ativo".equals(u.getStatus())) {
                            %>
                            <option value="<%= u.getIdUsuario()%>"><%= u.getNome()%></option>
                            <%          }
                                    }
                                }
                            %>
                        </select>
                    </div>

                    <div class="form-group">
                        <label>Selecione o Livro:</label>
                        <select name="id_livro" required>
                            <%
                                List<Livro> livros = (List<Livro>) request.getAttribute("listaLivros");
                                if (livros != null) {
                                    for (Livro l : livros) {
                                        if (l.getQuantidade() > 0) {
                            %>
                            <option value="<%= l.getIdLivro()%>"><%= l.getNome()%> (Disponível: <%= l.getQuantidade()%>)</option>
                            <%          }
                                    }
                                }
                            %>
                        </select>
                    </div>

                    <div class="form-group">
                        <label>Data de Retirada:</label>
                        <input type="date" name="data_emprestimo" required>
                    </div>

                    <div class="form-group">
                        <label>Devolução Prevista:</label>
                        <input type="date" name="data_devolucao_prevista" required>
                    </div>

                    <button type="submit" class="btn-salvar">Confirmar Empréstimo</button>
                </form>
            </div>

            <div class="box-lista">
                <h2>Registro de Movimentações</h2>
                <table>
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Leitor / Usuário</th>
                            <th>Livro Retirado</th>
                            <th>Empréstimo</th>
                            <th>Prazos (Previsto / Real)</th>
                            <th>Multa</th>
                            <th>Status</th>
                            <th>Ações</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            List<Emprestimo> lista = (List<Emprestimo>) request.getAttribute("listaEmprestimos");
                            if (lista != null) {
                                for (Emprestimo e : lista) {
                        %>
                        <tr>
                            <td><%= e.getIdEmprestimo()%></td>
                            <td><%= e.getNomeUsuario()%></td>
                            <td><strong><%= e.getNomeLivro()%></strong></td>
                            <td><%= e.getDataEmprestimo()%></td>
                            <td>
                                Previsto: <%= e.getDataDevolucaoPrevista()%><br>
                                Real: <%= (e.getDataDevolucaoReal() != null) ? e.getDataDevolucaoReal() : "Pendente"%>
                            </td>
                            <td style="color: <%= e.getMulta() > 0 ? "#e74c3c" : "#2c3e50"%>; font-weight: bold;">
                                R$ <%= String.format("%.2f", e.getMulta())%>
                            </td>
                            <td>
                                <span class="<%= "Ativo".equals(e.getStatus()) ? "status-ativo" : "status-dev"%>">
                                    <%= e.getStatus()%>
                                </span>
                            </td>
                            <td>
                                <% if ("Ativo".equals(e.getStatus())) {%>
                                <a href="EmprestimoController?action=devolver&id=<%= e.getIdEmprestimo()%>" 
                                   class="btn-action" 
                                   onclick="return confirm('Confirmar devolução do livro hoje?')">Receber Livro</a>
                                <% } else { %>
                                -
                                <% } %>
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