<p align="center">
  <img src="assets/banner.svg" alt="Duas contas do Claude abertas lado a lado no mesmo Mac, cada uma com sua cor" width="100%">
</p>

<h1 align="center">claude-multiconta</h1>

<p align="center">
  Use a sua conta do Claude e a do trabalho ao mesmo tempo, no mesmo Mac.<br>
  Jogue este projeto no Claude e ele configura. Você só faz o login.
</p>

<p align="center"><a href="README.md">Read in English</a></p>

O app do Claude mantém uma conta logada por vez. Se a empresa te dá uma segunda conta, você passa o dia saindo e entrando.

O claude-multiconta cria um atalho para cada conta, com o ícone do Claude na cor que você escolher. Amarelo abre a pessoal, roxo abre a do trabalho. As duas ficam logadas e abertas.

## Como usar

1. **[Baixe o ZIP](https://github.com/ricardochristovao/claude-multiconta/archive/refs/heads/main.zip)**
2. Abra o Claude no Mac, vá para a aba **Code** (`</>`) e arraste o ZIP para a conversa.
3. Diga o que você quer:

   > Configure duas contas com este projeto. A atual é a Pessoal, em amarelo. A nova é a Trabalho, em roxo.

O Claude confere o Mac, cria os atalhos e explica a única parte que ele não faz: o login.

## O que você ganha

- 🔐 **Logins separados.** Cada conta tem sua própria pasta de dados.
- 🎯 **A janela certa.** Se a conta já estiver aberta, o atalho traz a janela dela, sem abrir outra.
- 🚦 **Aviso no login.** Com dois Claudes abertos, o primeiro login pode cair na conta errada. O atalho avisa antes.
- 💬 **Conversas que vão junto.** Copie conversas da aba Code para outra conta. As originais ficam como estão.
- 🎨 **Suas cores.** Os ícones são gerados no seu Mac, a partir do Claude que você já tem.
- ↩️ **Fácil de desfazer.** O atalho vai para o Lixo e os dados ficam.

## Bom saber

- **O Dock continua mostrando o ícone laranja** nas janelas abertas, porque é o mesmo app. Os atalhos coloridos levam à certa. Usar tema claro em uma conta e escuro na outra também ajuda.
- **A pasta `~/.claude` é compartilhada:** skills, configurações e histórico do Claude Code. Para separação total, use outro usuário do Mac.
- **Conectores e plugins da conta** precisam ser adicionados de novo em cada uma.
- **Chats comuns não são copiados,** porque ficam na conta online. Confira as regras da sua empresa antes de levar conversas de uma conta para outra.
- **Depende de detalhes internos do app.** Testado no macOS 26.7 com o Claude 19.39161. Uma atualização pode mudar algo.
- **Windows e Linux** ainda não têm suporte.

Para usar pelo terminal, instalar como plugin, copiar conversas ou desfazer, veja o [README em inglês](README.md).

Se isso te poupou de mais um logout, uma ⭐ ajuda outras pessoas a encontrar o projeto.

Projeto independente, sem vínculo com a Anthropic. Claude é marca da Anthropic. [Licença MIT](LICENSE).
