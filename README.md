# Ritmo · iPhone

Primeira versão nativa em SwiftUI, para iOS 17 ou superior. Visual preto carbono com verde lima. Sem dependências externas, login ou backend.

## Abrir e testar

1. Abra `Ritmo.xcodeproj` no Xcode 16 ou superior.
2. Selecione o esquema **Ritmo** e um simulador com iOS 17 ou superior instalado.
3. Execute com **Run** (⌘R).
4. Para instalar no iPhone, conecte o aparelho e escolha sua equipe Apple em **Signing & Capabilities**. A instalação em aparelho exige assinatura; o projeto não inclui credenciais.

Se não houver um runtime compatível instalado, o Xcode precisa instalar um em Settings > Components/Platforms, dependendo da versão. Este ambiente só expôs um runtime iOS 15 incompatível com o host, e o serviço CoreSimulator não ficou disponível.

## O que está implementado

- **Hoje:** atividade do dia, sete dias da semana e retomada de uma sessão em andamento.
- **Plano:** consulta de qualquer ficha a qualquer momento; acesso à execução de cada exercício sem iniciar uma sessão.
- **Ficha editável:** dia, nome, duração prevista, séries, repetições/tempo, descanso e substituição por outro exercício do catálogo inicial. Um exercício não pode aparecer duas vezes na mesma ficha.
- **Sessão:** carga, repetições/segundos, conclusão por série, descanso baseado no relógio, descarte e conclusão parcial com duração confirmada. Os últimos pesos do mesmo treino são sugeridos na próxima sessão. A duração sugerida usa o tempo desde o início, inclusive interrupções; pode ser corrigida ao concluir.
- **Persistência:** alterações e séries são gravadas após cada mudança, de forma atômica. Uma sessão pode ser retomada depois de fechar o app. Falhas de leitura são informadas e não sobrescrevem silenciosamente o arquivo existente.
- **Tênis e cardio:** registro manual de data e duração. Várias atividades no mesmo dia são permitidas.
- **Evolução:** calendário mensal navegável, detalhes por dia, sessões, minutos, dias ativos e exclusão de registros com confirmação. O histórico começa vazio, sem dados demonstrativos.
- **Constância:** semanas consecutivas com a meta de dias ativos cumprida; padrão de quatro dias, ajustável. Vários treinos no mesmo dia contam como um dia ativo. A semana atual incompleta não quebra a sequência anterior; uma semana passada sem a meta quebra. Descanso não é registrado como treino. Alterar a meta recalcula a sequência histórica.
- **Vídeos locais:** importação MP4 pelo Arquivos, reprodução com controles e loop, armazenamento persistente offline, tamanho ocupado e remoção por exercício. Limite de 30 MB por arquivo; recomendação de clipes de 8–15 s. Vídeos precisam ser compatíveis com o player nativo do iOS. Um mesmo exercício compartilha seu clipe entre fichas.
- Texto dinâmico e rótulos de acessibilidade nos principais controles.

## Plano inicial acordado

| Dia | Atividade |
| --- | --- |
| Segunda à noite | Tênis · 60 min |
| Terça | Superiores + core |
| Quarta | Inferiores A |
| Quinta | Cardio + mobilidade |
| Sexta | Inferiores B |
| Sábado | Descanso ou caminhada leve opcional |
| Domingo | Descanso |

Os exercícios e as duas séries iniciais correspondem à última ficha aprovada na conversa. A duração da musculação é uma estimativa editável. A ficha é uma adaptação inicial para pouca experiência em musculação, tênis e hipertrofia de pernas/glúteos; técnica, cargas e sintomas precisam de avaliação presencial. O relato de dor posterior da perna permanece registrado nas informações do plano.

Referências de contexto, sem sugerir que essas entidades prescreveram esta ficha:

- [StrengthLog · força para tênis](https://www.strengthlog.com/strength-training-for-tennis/)
- [USTA · aquecimento dinâmico](https://www.usta.com/en/home/improve/tips-and-instruction/national/dynamic-warm-up-and-flexibility-training.html)
- [ITF · resistência](https://www.world.tennis/en/news-and-media/articles/tennis-science-endurance-training/)

## Biblioteca e vídeos de demonstração

A aba Biblioteca permite consultar 31 exercícios por nome, equipamento e área: Superiores, Inferiores, Core, Mobilidade e Cardio. O filtro “Somente no meu plano” destaca os movimentos presentes nas fichas salvas. Consultar a biblioteca não altera as fichas nem registra atividade. As páginas de referência não apresentam séries ou cargas como prescrição.

Os 18 clipes previamente aprovados, de até 30 segundos, estão vinculados aos exercícios. Toque em “Assistir demonstração” para carregar o player oficial do YouTube; exige internet. Os exercícios novos mostram “Vídeo pendente” até a seleção de uma demonstração.

Para assistir offline, importe um MP4 próprio ou autorizado pela página do exercício. O app mantém o arquivo no aparelho e prioriza sua reprodução. Os links do YouTube não são downloads; download automático continua pendente.

A atualização substitui o antigo item genérico de mobilidade pelos cinco movimentos específicos, preservando os demais exercícios editados e o histórico.

## Meta semanal e ajustes

A meta inicial de quatro dias é uma preferência ajustável; não determina os dias do plano. São contados dias diferentes com atividade concluída registrada, de segunda a domingo. Tênis, musculação e cardio contam. O botão “Ajustar meta” na tela Hoje abre os ajustes. A engrenagem com o texto “Ajustes” substitui o antigo ícone de controles; a marca truncada do canto esquerdo foi removida.

## Dados e privacidade

Plano, histórico, sessão atual, meta e vídeos são mantidos em Application Support/Ritmo dentro do contêiner do app. Não há telemetria própria, conta, sincronização ou serviço remoto de treino. O player online se conecta ao YouTube/Google. Remover o app remove seus dados locais; backup e exportação dentro da interface ainda não foram implementados. Os testes usam um diretório temporário isolado.

## Ícone

O projeto usa PNGs locais de ícone para permitir compilar sem o serviço de simuladores. O catálogo de ícones original também acompanha os arquivos em Design, para usar na preparação de uma distribuição por TestFlight/App Store.

## Verificação

Execute os testes da lógica no Mac:

```sh
./test.sh
```

Eles verificam limites semanais, dias únicos, sequência com semana atual em aberto, quebra por semana passada, retomada, gravação em disco, conclusão, reaproveitamento de cargas, descarte, serialização e proteção de arquivo inválido contra sobrescrita.

Para compilar sem assinatura:

```sh
xcodebuild -project Ritmo.xcodeproj -scheme Ritmo -sdk iphoneos -destination 'generic/platform=iOS' CODE_SIGNING_ALLOWED=NO build
```

O teste de interface em simulador/aparelho ainda precisa ser feito antes de considerar esta versão pronta para uso diário. Não foi publicada em TestFlight ou App Store.
