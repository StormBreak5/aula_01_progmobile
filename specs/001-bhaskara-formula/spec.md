# Feature Specification: Fórmula de Bhaskara

**Feature Branch**: `001-bhaskara-formula`  
**Created**: 2026-02-27  
**Status**: Draft  
**Input**: User description: "nova função para conseguir fazer a fórmula de bhaskara, memorizando o A B e C, calculando o Delta e retornando X' e X\""

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Inserir Coeficientes e Calcular as Raízes (Priority: P1)

O usuário deseja resolver uma equação de segundo grau do tipo `ax² + bx + c = 0` diretamente na calculadora. Ele utiliza um modo específico para a fórmula de Bhaskara, onde informa os valores de A, B e C separadamente. Após confirmar os três coeficientes, o sistema calcula o discriminante (Delta) e exibe os dois resultados: X' e X".

**Why this priority**: É a funcionalidade principal. Sem ela, o modo Bhaskara não tem utilidade. Trata-se do fluxo crítico que entrega o valor ao usuário.

**Independent Test**: Pode ser testado inteiramente inserindo A=1, B=-5, C=6 e verificando que o sistema exibe X'=3 e X"=2, bem como Delta=1.

**Acceptance Scenarios**:

1. **Given** que o usuário abriu o modo Bhaskara, **When** ele insere A=1, B=-5, C=6 e solicita o cálculo, **Then** o sistema exibe Delta=1, X'=3 e X"=2.
2. **Given** que o usuário abriu o modo Bhaskara, **When** ele insere A=1, B=2, C=1 (equação com raiz dupla), **Then** o sistema exibe Delta=0 e X'=X"=-1.
3. **Given** que o usuário abriu o modo Bhaskara, **When** ele insere valores e confirma cada coeficiente no momento correto, **Then** o sistema armazena cada valor de A, B e C separadamente, sem misturá-los.

---

### User Story 2 - Delta Negativo (Sem Raízes Reais) (Priority: P2)

Quando os coeficientes informados resultam em Delta negativo, a equação não possui raízes reais. O sistema deve reconhecer essa situação e informar ao usuário de forma clara, sem exibir valores inválidos.

**Why this priority**: Tratar esse caso é essencial para a integridade dos resultados. Sem isso, o sistema pode travar ou exibir mensagens de erro incompreensíveis.

**Independent Test**: Pode ser testado inserindo A=1, B=0, C=1 e verificando que o sistema exibe a mensagem de Delta negativo (sem raízes reais), em vez de X' e X".

**Acceptance Scenarios**:

1. **Given** que o usuário abriu o modo Bhaskara, **When** ele insere A=1, B=0, C=1, **Then** o sistema exibe Delta=-4 e uma mensagem informando que não existem raízes reais.
2. **Given** que o usuário visualizou a mensagem de Delta negativo, **When** ele deseja tentar novos coeficientes, **Then** ele consegue limpar os valores e iniciar uma nova entrada sem precisar reiniciar a calculadora.

---

### User Story 3 - Limpar e Refazer o Cálculo (Priority: P3)

O usuário pode querer corrigir um coeficiente que digitou errado ou simplesmente realizar um novo cálculo de Bhaskara com valores diferentes.

**Why this priority**: Melhora a usabilidade; o usuário não deve ser forçado a sair e entrar novamente no modo para corrigir um erro.

**Independent Test**: Pode ser testado inserindo A=2, B=3, C=1, confirmando os resultados, depois acionando a função de limpar e inserindo novos valores A=1, B=0, C=-4, e verificando que o novo resultado é correto.

**Acceptance Scenarios**:

1. **Given** que o usuário já obteve um resultado de Bhaskara, **When** ele aciona a função de limpar/resetar, **Then** os campos A, B e C voltam ao estado inicial e o sistema está pronto para uma nova entrada.
2. **Given** que o usuário está no passo de inserir B, **When** ele percebe que inseriu A errado e aciona limpar, **Then** o fluxo reinicia do passo de inserção de A.

---

### Edge Cases

- O que acontece quando `A = 0`? (A equação não é de segundo grau — a Bhaskara é indefinida para A=0.)
- Como o sistema lida com valores de ponto flutuante (ex.: A=1.5, B=3.2, C=-0.8)?
- O que acontece quando o usuário tenta confirmar um coeficiente sem ter inserido nenhum dígito?
- Como o sistema exibe raízes não inteiras (ex.: X'=1.5, X"=-2.666...)?

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: O sistema DEVE oferecer um modo de operação específico para a fórmula de Bhaskara, separado dos modos de cálculo padrão.
- **FR-002**: O sistema DEVE solicitar os coeficientes A, B e C em etapas sequenciais e armazenar cada valor individualmente após confirmação do usuário.
- **FR-003**: O sistema DEVE calcular o valor de Delta conforme a fórmula `Δ = B² - 4AC` após o usuário confirmar os três coeficientes.
- **FR-004**: O sistema DEVE calcular e exibir os valores de X' e X" conforme as fórmulas `X' = (-B + √Δ) / 2A` e `X" = (-B - √Δ) / 2A` quando Delta for maior ou igual a zero.
- **FR-005**: O sistema DEVE exibir o valor do Delta calculado junto com os resultados de X' e X".
- **FR-006**: Quando Delta for negativo, o sistema DEVE exibir o valor do Delta e informar ao usuário que a equação não possui raízes reais, sem realizar a extração de raiz quadrada de valor negativo.
- **FR-007**: Quando `A = 0`, o sistema DEVE informar ao usuário que os coeficientes informados não configuram uma equação do segundo grau e não executar o cálculo de Bhaskara.
- **FR-008**: O sistema DEVE oferecer uma ação de limpar/resetar que permita ao usuário reiniciar a entrada dos coeficientes sem sair do modo Bhaskara.

### Key Entities

- **Coeficientes (A, B, C)**: Os três números que definem a equação do segundo grau. Cada um é um valor numérico (positivo, negativo ou zero) inserido individualmente pelo usuário.
- **Delta (Discriminante)**: Valor intermediário calculado como `B² - 4AC`. Determina a natureza das raízes.
- **Raízes (X', X")**: Os dois valores de X que satisfazem a equação. Existem apenas quando Delta ≥ 0. São os resultados finais exibidos ao usuário.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: O usuário conclui um cálculo completo de Bhaskara (inserir A, B, C e obter X' e X") em menos de 30 segundos.
- **SC-002**: 100% dos cenários de aceitação descritos nas User Stories (Delta positivo, Delta zero, Delta negativo, coeficiente inválido) retornam o resultado esperado sem erro.
- **SC-003**: Nenhuma mensagem de erro interna ou estado inválido é exibido para o usuário em qualquer um dos cenários de edge case documentados.
- **SC-004**: Os resultados X' e X" exibidos são matematicamente corretos (verificável por cálculo manual) para qualquer conjunto de entradas A, B e C com A ≠ 0.

## Assumptions

- A calculadora já possui um mecanismo de inserção de dígitos e um fluxo sequencial de operações que pode ser adaptado para o modo Bhaskara.
- O modo Bhaskara será ativado por um botão ou ação explícita do usuário na interface da calculadora.
- Os resultados serão exibidos com casas decimais suficientes para representar raízes não inteiras com precisão adequada (comportamento padrão de ponto flutuante).
- Não é necessário suporte a raízes complexas (números imaginários) nesta versão; Delta negativo é tratado como "sem raízes reais".
