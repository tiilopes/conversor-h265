# Conversor H.265 (NVENC)

Arquivo `.bat` para Windows: arraste um ou mais vídeos sobre ele e a conversão para H.265 é feita pela GPU NVIDIA.

## Recursos
- Qualidade constante (CQ 26), preset `p7`, duas passagens e 10 bits
- Barra de progresso verde com velocidade e tempo restante
- Relatório do espaço economizado
- Apaga o convertido se ele não ficar menor que o original
- Pergunta se deve enviar o original para a Lixeira

## Requisitos
- Windows 10 ou 11
- Placa NVIDIA com NVENC HEVC e suporte a B-frames (testar no seu modelo), com driver atualizado
- ffmpeg e ffprobe no PATH: `winget install Gyan.FFmpeg`

## Como usar
1. Baixe o `converter_h265.bat`.
2. Arraste os vídeos para cima dele.
3. O resultado sai na mesma pasta, com `_h265` no nome.

## Telas
*Imagens ilustrativas, com valores de exemplo.*

### Convertendo
![Conversão em andamento](https://github.com/tiilopes/conversor-h265/blob/main/progresso.png?raw=true)

### Resultado
![Relatório final](https://github.com/tiilopes/conversor-h265/blob/main/resultado.png?raw=true)

## Ajustes
- `set "CQ=26"`: menor dá mais qualidade, maior dá arquivo menor.
- Mais velocidade: troque `p7` por `p5` e `fullres` por `qres`.

## Aviso
A conversão tem perdas. Confira o vídeo convertido antes de apagar o original.
