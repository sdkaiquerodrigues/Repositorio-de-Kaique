package controller;

import dao.UsuarioDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.Date;
import java.util.List;
import model.Usuario;

@WebServlet("/UsuarioController")
public class UsuarioController extends HttpServlet {

    private final UsuarioDAO dao = new UsuarioDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String acao = request.getParameter("action");
        if (acao == null) {
            acao = "listar";
        }

        switch (acao) {
            case "listar":
                List<Usuario> lista = dao.listarTodos();
                request.setAttribute("listaUsuarios", lista);
                request.getRequestDispatcher("usuarios.jsp").forward(request, response);
                break;

            case "excluir":
                int idExcluir = Integer.parseInt(request.getParameter("id"));
                try {
                    dao.excluir(idExcluir);
                } catch (Exception e) {
                    request.setAttribute("erro", "Não é possível excluir um usuário com empréstimos ativos.");
                }
                response.sendRedirect("UsuarioController?action=listar");
                break;

            case "editar":
                int idEditar = Integer.parseInt(request.getParameter("id"));
                Usuario u = dao.buscarPorId(idEditar);
                request.setAttribute("usuarioEditar", u);

                request.setAttribute("listaUsuarios", dao.listarTodos());
                request.getRequestDispatcher("usuarios.jsp").forward(request, response);
                break;

            case "logout":
                HttpSession session = request.getSession(false);
                if (session != null) {
                    session.invalidate();
                }
                response.sendRedirect("login.jsp");
                break;
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String acao = request.getParameter("action");

        if ("login".equals(acao)) {
            String email = request.getParameter("email");
            String senha = request.getParameter("senha");

            Usuario usuarioValido = dao.autenticar(email, senha);

            if (usuarioValido != null) {
                HttpSession sessao = request.getSession();
                sessao.setAttribute("usuarioLogado", usuarioValido);

                if ("admin@biblioteca.com".equals(usuarioValido.getEmail())) {
                    response.sendRedirect("UsuarioController?action=listar"); 
                } else {
                    response.sendRedirect("LivroController?action=listar");
                }
            } else {
                request.setAttribute("erro", "E-mail ou senha incorretos!");
                request.getRequestDispatcher("login.jsp").forward(request, response);
            }
        } else if ("salvar".equals(acao)) {
            String idStr = request.getParameter("id_usuario");
            String nome = request.getParameter("nome");
            String dataStr = request.getParameter("data_nascimento");
            String email = request.getParameter("email");
            String senha = request.getParameter("senha");
            String status = request.getParameter("status");

            if (nome == null || nome.trim().isEmpty() || senha == null || senha.trim().isEmpty() || dataStr.trim().isEmpty()) {
                request.setAttribute("erro", "Campos obrigatórios vazios!");
                request.setAttribute("listaUsuarios", dao.listarTodos());
                request.getRequestDispatcher("usuarios.jsp").forward(request, response);
                return;
            }

            Usuario u = new Usuario();
            u.setNome(nome);
            u.setDataNascimento(Date.valueOf(dataStr));
            u.setEmail(email.isEmpty() ? null : email);
            u.setSenha(senha);
            u.setStatus(status);

            if (idStr == null || idStr.isEmpty()) {
                dao.cadastrar(u);
            } else {
                u.setIdUsuario(Integer.parseInt(idStr));
                dao.editar(u);
            }
            response.sendRedirect("UsuarioController?action=listar");
        } else if ("salvarPublico".equals(acao)) {
            String nome = request.getParameter("nome");
            String dataStr = request.getParameter("data_nascimento");
            String email = request.getParameter("email");
            String senha = request.getParameter("senha");
            String status = request.getParameter("status");

            model.Usuario u = new model.Usuario();
            u.setNome(nome);
            u.setDataNascimento(Date.valueOf(dataStr));
            u.setEmail(email);
            u.setSenha(senha);
            u.setStatus(status);

            dao.cadastrar(u);

            // Após cadastrar, já faz o login automático para facilitar
            HttpSession sessao = request.getSession();
            sessao.setAttribute("usuarioLogado", u);
            response.sendRedirect("LivroController?action=listar"); // Joga ele direto para ver os livros
        }

    }
}
