# Verificação da biblioteca e usabilidade — 6/11/2026

- Build de Debug para iOS Simulator: BUILD SUCCEEDED (arm64 e x86_64).
- Testes de domínio passaram: calendário, dias ativos, sequência, persistência e recuperação da sessão, histórico e proteção de JSON inválido.
- Testes adicionais passaram: IDs únicos no catálogo, cobertura das cinco categorias, busca sem distinção de caixa ou acentos, combinação nome/equipamento, filtro por área e por exercícios do plano.
- Confirmado por teste que a cadeira extensora pertence ao catálogo e não foi adicionada ao plano. Meta semanal existente preservada.
- 31 movimentos na biblioteca; 18 com links de vídeos aprovados. Os demais têm indicação de vídeo pendente.
- Não foi concluída a validação visual da nova interface em aparelho/simulador. A tentativa de execução pela interface do Xcode permaneceu direcionada ao iPhone físico bloqueado e foi cancelada. A compilação separada para simulador foi concluída.
- Projeto do usuário em Documents/Ritmo atualizado sem substituir configurações de assinatura.

## Refinamento visual

Build para simulador e testes de domínio passaram após o refinamento. A revisão visual em aparelho ainda está pendente. Não houve alterações nos modelos ou na persistência.

## Sequência flexível — 11/11/2026

- Build de Debug para iOS Simulator: BUILD SUCCEEDED.
- Testes de domínio passaram, incluindo treino pendente, troca, avanço após registro retroativo, sequência atravessando o fim de semana, tênis fixo, descanso sem apagar pendência, persistência e leitura de arquivos sem os novos campos.
- A conferência visual da interação no iPhone permanece pendente.

## Quatro dias e bicicleta — 23/11/2026

- Testes de domínio passaram: divisão de segunda a quinta, dois treinos superiores e dois inferiores, bicicleta no final de superiores B, categorias e IDs únicos.
- Migração de JSON sem versão testada com backup exato do arquivo original, preservação do histórico e meta, execução única e preservação de edições posteriores.
- Sessão antiga em andamento mantém a ficha e migra depois da conclusão; registros de tênis não avançam a sequência de força.
- Build Debug para iOS Simulator passou fora do sandbox; dentro dele os plugins de macros Swift ficaram bloqueados.
- Doze movimentos com vídeos de 2025, publicação visível e durações aproximadas de 9–53 s. Reprodução, cenas e duração do player conferidas no navegador. Quatro usam início/fim do tutorial da própria G4; teste verifica URLs e limites dos trechos.
- Remada na polia baixa da G4, crucifixo inverso com apoio e agachamento dividido com apoio continuam pendentes de vídeo compatível.
- Build final para iOS Simulator e build assinado para iPhone passaram.
- Build assinado instalado com sucesso no iPhone de Cynara após reconectar/desbloquear o aparelho. Instalação confirmada pelo CoreDevice para com.cynara.ritmo. Validação visual da interface no aparelho ainda pendente.

## Revisão dos inferiores e cobertura de vídeos — 23/11/2026

- Inferiores A com cinco movimentos e B com seis; duas séries iniciais em todos os exercícios de força. Panturrilha e flexora nos dois dias; abdução de quadril incluída.
- Migração da versão instalada 20261123 para 2026112302 testada, com histórico preservado e backup distinto da migração anterior.
- Remada substituída pela variação articulada da G4, com ID próprio para não reutilizar vídeos locais da polia baixa.
- Testes de domínio passaram. Cobertura exige vídeo, duração e publicação em cada movimento de força do plano; detectou e permitiu corrigir vínculo ausente do desenvolvimento com halteres.
- Vídeos do crucifixo com apoio (7 s, 2025), afundo com apoio no chão (13 s, novembro de 2024), abdução (trecho de 44 s, 2025) e remada articulada G4 (trecho de 19 s, 2025) conferidos no navegador. Datas e diferenças de equipamento ficam explícitas no app.

- Build final assinado para iPhone e build para iOS Simulator passaram. Instalação da revisão no iPhone confirmada pelo CoreDevice.
