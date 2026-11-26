# Windows Debloat

Otimizador e debloat do Windows 10 e 11 para jogos. Interface gráfica, tudo com backup e com um botão para voltar como estava.

## Baixar e usar

1. Na página **Releases** do repositório, baixe o `Windows_Debloat.zip` da versão mais nova.
2. Clique com o botão direito no `.zip` > **Propriedades** > marque **Desbloquear** > **OK**.
3. Extraia e dê dois cliques em `Windows_Debloat.bat`. Aceite o pedido de administrador.

Se aparecer "O Windows protegeu o computador", clique em **Mais informações** > **Executar assim mesmo**. Isso acontece com qualquer programa sem assinatura digital paga.

## O que tem

| Aba | O que faz |
|---|---|
| Hardware | Escolhe processador (AMD/Intel) e placa de vídeo (NVIDIA/AMD/Intel). Já vem marcado o que foi detectado |
| Diagnóstico | Confere sozinho: taxa de atualização do monitor, cabo ligado na placa-mãe, Resizable BAR, XMP/EXPO, canal duplo da memória, espaço e tipo do disco, driver de vídeo, entre outros. Só lê, não muda nada |
| Otimizações | Mais de 40 ajustes separados por grupo, com perfis Equilibrado, Competitivo e Personalizado |
| Inicialização | Liga e desliga o que abre junto com o Windows |
| Remover apps | Remove apps de fábrica inúteis (lista fechada e segura) e o OneDrive |
| Instalar apps | Instala Discord, Steam, Epic, Battle.net, LoL e outros pelo winget, da fonte oficial |
| Checklist | O que mexer na BIOS e no painel da placa de vídeo |

## Segurança

- Antes de mudar qualquer coisa, o valor original é salvo em `C:\ProgramData\WindowsDebloat\backup.json`. O botão **Restaurar como estava** volta exatamente como era.
- Cria um ponto de restauração do Windows antes de aplicar e avisa se não conseguir.
- Não desliga Windows Defender, Windows Update, proteções contra Spectre/Meltdown, nem mexe em `bcdedit`.
- A limpeza de temporários só apaga dentro de pastas `Temp` e `Cache`, e nunca segue atalhos de pasta (junctions).
- A remoção do OneDrive nunca apaga a pasta com seus arquivos e avisa antes se tiver arquivo só na nuvem.

Tudo o que o programa faz fica em `C:\ProgramData\WindowsDebloat\log.txt`.

## Estrutura do projeto

```
src/                 o código, separado por parte (montado em ordem pelo número do arquivo)
  00-cabecalho.bat   as linhas de .bat que abrem o PowerShell
  01-inicio.ps1      versão, administrador, pastas
  02-registro.ps1    registro, powercfg e backup
  ...
  tela.xaml          o visual da janela
  icone.ico          o ícone
build.ps1            junta tudo em dist/Windows_Debloat.bat e gera o .zip
projeto.json         versão e repositório usados no build local
.github/workflows/   publicação automática
```

Para mexer: edite os arquivos em `src/` e rode no PowerShell:

```powershell
.\build.ps1
```

O resultado sai em `dist/`.

## Publicar uma versão nova

Pelo site do GitHub: aba **Actions** > **Publicar versão** > **Run workflow** > digite a versão (ex: `4.2`).

Ou pelo terminal:

```bash
git tag v4.2
git push --tags
```

O GitHub monta o `.bat`, cria a Release com o `.zip` e atualiza o `versao.txt`. Quem estiver usando uma versão antiga vê o aviso **"Versão nova disponível"** na barra lateral do programa.
