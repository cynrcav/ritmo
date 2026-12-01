# Ritmo · iPhone

Primeira versão nativa em SwiftUI, para iOS 17 ou superior. Visual preto carbono com verde lima. Sem dependências externas, login ou backend.

## Instalar a versão mais recente no próprio iPhone

Em um **Mac com Xcode completo**, entre na sua conta Apple em Xcode > Settings > Accounts. Na primeira instalação, conecte e desbloqueie o iPhone, confirme “Confiar neste computador” e ative Ajustes > Privacidade e Segurança > Modo de Desenvolvedor. O Xcode precisa reconhecer o aparelho e configurar a assinatura automática do projeto com sua equipe Apple. Uma conta Apple gratuita serve para testar no próprio iPhone, mas a autorização expira em sete dias e exige nova instalação.

Depois da preparação inicial, dentro do repositório, execute:

```sh
bash ./install-iphone.sh
```

O script baixa a `main` mais recente para uma pasta temporária, compila com assinatura de desenvolvimento e instala no único iPhone conectado. Ele não modifica sua cópia local do código e não apaga o app ou seus dados. Se houver mais de um iPhone, use `RITMO_DEVICE_ID=<identificador> bash ./install-iphone.sh`; os identificadores aparecem na mensagem do script. Se sua equipe Apple for diferente da que consta no projeto, use `RITMO_TEAM_ID=<id-da-equipe> bash ./install-iphone.sh`. A instalação pode ser recusada pelo iOS se o app existente tiver outra assinatura; nesse caso, preserve os dados antes de considerar uma reinstalação.

Este fluxo instala no aparelho ligado ao Mac. O build sem assinatura do GitHub Actions não pode ser instalado diretamente no iPhone.

## Plano vigente · Treininhos · 1/12/2026

Este plano substitui a ficha de quatro dias de 23/11/2026. Tênis continua separado, na segunda-feira e em outro horário. A ficha começa com duas séries de trabalho por exercício, exceto o levantamento romeno de quinta, que usa três; séries leves de preparação não contam.

| Dia | Foco | Duração estimada |
| --- | --- | ---: |
| Segunda | Costas e bíceps; tênis em outro horário | 45 min |
| Terça | Inferiores A · quadríceps e glúteos | 50 min |
| Quarta | Peito, ombros e tríceps; bicicleta | 50 min |
| Quinta | Inferiores B · posteriores e glúteos | 50 min |

A ficha detalhada fica no app. Comece com 2–3 repetições em reserva. Ao completar o topo da faixa em todas as séries com técnica estável, aumente a menor carga disponível e volte ao início da faixa. Após 3–4 semanas, se a recuperação estiver boa, pode acrescentar uma série à elevação pélvica de terça e/ou quinta. Faça 5–7 minutos de aquecimento geral e séries leves de preparação. Se o tênis de segunda deixar as pernas fatigadas na terça, reduza a carga ou faça uma série por exercício. Interrompa movimentos que provoquem dor aguda.

Na quinta, a flexão de joelho em pé na G4 foi retirada da ficha; o levantamento romeno passa a três séries de 8–12 repetições, com 120 segundos de descanso, carga leve a moderada e amplitude confortável, sem forçar o alongamento. A alteração preserva o histórico e cria uma cópia anterior em `training-before-thursday-adjustment.json` quando atualiza a ficha já salva.

As demonstrações externas abrem páginas da MuscleWiki e precisam de internet. São referências de movimento, não vídeos específicos da Life Fitness G4; algumas mostram variações diferentes. Não foi associada uma demonstração específica ao agachamento sumô porque a página recebida era uma lista geral, sem esse movimento confirmado. Datas de publicação e duração dos clipes não foram confirmadas.

## Plano anterior · 23/11/2026

O conteúdo abaixo documenta a versão anterior à ficha atual, para referência histórica.

## Revisão dos inferiores · 23/11/2026

Esta revisão substitui os exercícios de inferiores da versão anterior e começa com duas séries por exercício de força:

- Inferiores A (terça, cerca de 45 min): agachamento com halter, agachamento dividido com apoio, extensora G4, flexora em pé G4 e panturrilha.
- Inferiores B (quinta, cerca de 50 min): terra romeno, ponte de glúteos com carga, agachamento dividido com apoio, flexora em pé G4, abdução de quadril na polia e panturrilha.
- Segunda e quarta continuam como superiores A e B, com tênis na segunda e bicicleta após superiores de quarta.
- Nas primeiras duas semanas, duas séries. Acrescentar a terceira série ao agachamento, terra romeno e ponte apenas conforme execução e recuperação, ajustando a ficha com orientação presencial. Não há aumento automático de séries.
- Remada de superiores A passa a ser a remada sentada nos braços articulados da G4, em substituição à polia baixa. Usa outro ID para preservar os vídeos locais da variação anterior.

Todos os 16 movimentos de força desta ficha têm demonstração vinculada e conferida no navegador. Novas referências: [remada G4, 2025](https://www.youtube.com/watch?v=4dQfq6A13LQ&t=19s), [crucifixo com apoio, 2025](https://www.youtube.com/watch?v=BVN_szsXXHo), [afundo no chão com apoio, novembro de 2024](https://www.youtube.com/watch?v=mVZHMkIX59k) e [abdução na polia, 2025](https://www.youtube.com/watch?v=Q7PT_5k4q9I&t=19s). O trecho da abdução tem 44 segundos e mostra outro modelo de polia, identificado no app. O afundo é a exceção de 2024; os demais vídeos da ficha são de 2025. Os exercícios fora da ficha na Biblioteca podem continuar sem vídeo.

Migração única da versão anterior (20261123) para 2026112302, com backup `training-before-revised-lower-plan.json`. Mantém histórico, meta, arquivos de vídeo e treinos personalizados. Sessões em andamento mantêm sua ficha e a revisão é aplicada ao finalizar ou descartar.

## Plano de quatro dias anterior · 23/11/2026

A divisão vigente substitui o plano inicial descrito nas seções históricas abaixo:

| Dia | Atividade |
| --- | --- |
| Segunda | Superiores A · costas e bíceps (30 min) + tênis em outro horário |
| Terça | Inferiores A · quadríceps e glúteos (35 min) |
| Quarta | Superiores B · peito, ombros e tríceps + bicicleta (45 min no total) |
| Quinta | Inferiores B · posterior e glúteos (35 min) |
| Sexta a domingo | Sem treino programado; troca manual disponível |

Duas séries por movimento de força; bicicleta com uma etapa de 10 minutos, aumentando até 15 conforme recuperação. A sequência flexível agora é Superiores A → Inferiores A → Superiores B → Inferiores B. Segunda oferece também um cartão de tênis, com registro independente. Tênis não avança a sequência da musculação. Aquecimento de 3–5 minutos e séries leves de preparação; bicicleta leve pode aquecer inferiores.

Na primeira abertura desta versão, o plano antigo é atualizado uma única vez, com cópia local `training-before-four-day-plan.json`. Histórico, meta, vídeos locais e treinos extras são preservados. Uma sessão antiga em andamento mantém sua ficha até ser concluída ou descartada; a migração ocorre em seguida. Edições posteriores não são redefinidas nas próximas aberturas.

Foram vinculadas demonstrações de 2025 para doze movimentos do plano, com duração aproximada de 9 a 53 segundos e publicação visível no app. Oito são vídeos curtos; quatro são trechos do tutorial da própria G4, publicado em 5/6/2025 pela US Fitness Products. O player incorporado recebe início e fim do trecho; o link externo abre o vídeo completo no ponto inicial. A reprodução foi conferida no navegador e as durações foram lidas do player. Animações e diferenças de variação (apoio sob calcanhares ou base elevada) são identificadas nas observações.

Na versão anterior, ficaram sem vídeo compatível confirmado: remada na polia baixa da G4, crucifixo inverso com peito apoiado e agachamento dividido com apoio. Essas lacunas são tratadas na revisão acima. O guia ilustrado da fabricante continua disponível para a G4. Não foram usados vídeos de montagem ou de outras máquinas como demonstração da estação.

Fontes selecionadas:

| Movimento | Publicação | Duração aproximada | Fonte |
| --- | --- | --- | --- |
| Agachamento goblet | 29/5/2025 | 53 s | [DUIN Sports Club](https://www.youtube.com/watch?v=K2Erw1hNijw) |
| Ponte no chão | 1/8/2025 | 36 s | [Cleveland Clinic](https://www.youtube.com/watch?v=R1OXPHRqehw) |
| Terra romeno | 28/7/2025 | 30 s | [Marombaniacos · animação](https://www.youtube.com/watch?v=3womIwZWNUo) |
| Panturrilha | 25/8/2025 | 43 s | [Lift Together](https://www.youtube.com/watch?v=0oOlvqnoF3g) |
| Rosca com halteres | 26/4/2025 | 16 s | [Dudu Personal Fit](https://www.youtube.com/watch?v=V8FilyofgxY) |
| Elevação lateral | 30/1/2025 | 14 s | [Renato Dutra](https://www.youtube.com/watch?v=8nrZTYVGJC4) |
| Desenvolvimento | 14/8/2025 | 19 s | [Dudu Personal Fit](https://www.youtube.com/watch?v=jraV0LeBqN4) |
| Tríceps com corda | 8/5/2025 | 11 s | [BlueFit · Leandro Twin](https://www.youtube.com/watch?v=oNfGj0QtT9Q) |
| Extensora / flexora em pé / supino / puxada na G4 | 5/6/2025 | trechos de 9 / 22 / 22 / 16 s | [US Fitness Products](https://www.youtube.com/watch?v=4dQfq6A13LQ) |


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

## Refinamento da interface

Textos de leitura ampliados, descrições reduzidas e categorias da Biblioteca em botões visíveis. O seletor Todos/Meu plano combina com a busca e com a categoria escolhida. Ajustes contém meta semanal e armazenamento; referências e privacidade ficam em Sobre o Ritmo, acessível pelo Plano.

## Registro posterior e download por arquivo

Hoje > Registrar atividade permite escolher qualquer treino e uma data passada. Em Evolução, selecione o dia e toque em Registrar neste dia. Fichas de força também oferecem Registrar treino já feito; o registro manual salva data e duração sem inventar séries ou cargas.

Na página do exercício, Vídeo offline oferece importação de MP4 e download por link HTTPS direto, com limite de 30 MB e verificação de reprodução antes de substituir o arquivo salvo. Os links atuais do catálogo são páginas do YouTube e continuam exigindo internet; ainda faltam arquivos ou links diretos para baixar essas demonstrações pelo app.

## Sugestão flexível de treinos

Hoje permite trocar a atividade por qualquer ficha ou descanso. A sequência é Superiores + core → Inferiores A → Cardio + mobilidade → Inferiores B → Superiores + core. A primeira sugestão usa o dia cadastrado; depois de apresentada uma atividade da sequência, ela permanece pendente até haver conclusão ou registro manual. Trocar a atividade não registra um treino.

O treino concluído continua visível no dia em que foi realizado; no próximo dia de academia, a sugestão avança. Registros retroativos usam a data da atividade, e o registro mais recente por data orienta a sequência. Tênis permanece sugerido na segunda e sábado/domingo são descanso, com troca manual disponível nesses dias. Tênis e descanso não apagam a atividade pendente da academia. A sugestão de amanhã reflete os registros já salvos, sem presumir que a atividade de hoje será concluída.

As escolhas são persistidas junto dos dados locais. Arquivos anteriores continuam compatíveis e o histórico existente é preservado.
