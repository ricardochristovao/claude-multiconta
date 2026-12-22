<p align="center">
  <img src="assets/banner.svg" alt="Clicar no atalho amarelo abre a conta pessoal; clicar no roxo abre a do trabalho" width="100%">
</p>

<h1 align="center">claude-multiconta</h1>

<p align="center">
  Use a sua conta do Claude e a do trabalho ao mesmo tempo, no mesmo computador.<br>
  Jogue este projeto no Claude e ele configura. Você só faz o login.
</p>

<p align="center"><a href="README.md">Read in English</a></p>

O app do Claude mantém uma conta logada por vez. Se a empresa te dá uma segunda conta, você passa o dia saindo e entrando.

O claude-multiconta cria um atalho para cada conta, com o ícone do Claude na cor que você escolher. Amarelo abre a pessoal, roxo abre a do trabalho. As duas ficam logadas e abertas.

## Como usar

1. Baixe o ZIP do seu sistema: **[Mac](https://github.com/ricardochristovao/claude-multiconta/releases/latest/download/claude-multiconta-mac.zip)** ou **[Windows (beta)](https://github.com/ricardochristovao/claude-multiconta/releases/latest/download/claude-multiconta-windows-beta.zip)**
2. Abra o app do Claude, vá para a aba **Code** (`</>`) e arraste o ZIP para a conversa.
3. Diga o que você quer:

   > Configure duas contas com este projeto. A atual é a Pessoal, em amarelo. A nova é a Trabalho, em roxo.

O Claude confere o computador, cria os atalhos e explica a única parte que ele não faz: o login.

## O que você ganha

- 🔐 **Logins separados.** Cada conta tem sua própria pasta de dados.
- 🎯 **A janela certa.** Se a conta já estiver aberta, o atalho traz a janela dela, sem abrir outra.
- 🚦 **Aviso no login.** Com dois Claudes abertos, o primeiro login pode cair na conta errada. O atalho avisa antes.
- 💬 **Conversas que vão junto.** Copie conversas da aba Code para outra conta, com o histórico e os arquivos. As originais ficam como estão.
- 🧩 **Plugins para levar.** Exporte os plugins de uma conta em ZIP, prontos para enviar à outra.
- 🟢 **Conta aberta à vista.** O ícone colorido mostra a bolinha no Dock enquanto a conta estiver aberta.
- 🎨 **Suas cores.** Os ícones são gerados no seu Mac, a partir do Claude que você já tem.
- ↩️ **Fácil de desfazer.** O atalho vai para o Lixo e os dados ficam.

## Windows (beta)

A versão para Windows é nova e só passou por testes automáticos, com um substituto do app do Claude. Peça ao Claude do mesmo jeito que no Mac. Ela ainda não copia conversas nem exporta plugins, e os ícones são a letra inicial do nome na cor escolhida. Se testar, [conte como foi](https://github.com/ricardochristovao/claude-multiconta/issues/new/choose), em português mesmo.

## Bom saber

- **O Dock também mostra um ícone laranja** para cada janela aberta, porque é o mesmo app. Os ícones coloridos levam à certa, e encerrar um deles fecha só aquela conta. Usar tema claro em uma conta e escuro na outra também ajuda.
- **A pasta `~/.claude` é compartilhada:** skills, configurações e histórico do Claude Code. Para separação total, use outro usuário do Mac.
- **Conectores e plugins da conta** precisam ser adicionados de novo em cada uma.
- **Chats comuns não são copiados,** porque ficam na conta online. Confira as regras da sua empresa antes de levar conversas de uma conta para outra.
- **Depende de detalhes internos do app.** A versão do Mac foi testada no macOS 26.7 com o Claude 19.39161. Uma atualização pode mudar algo.
- **Linux** ainda não tem suporte.

Para usar pelo terminal, instalar como plugin, copiar conversas ou desfazer, veja o [README em inglês](README.md).

Se isso te poupou de mais um logout, uma ⭐ ajuda outras pessoas a encontrar o projeto.

Projeto independente, sem vínculo com a Anthropic. Claude é marca da Anthropic. [Licença MIT](LICENSE).
