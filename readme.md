# 💸 Gerador de Despesas e Honorários Recorrentes (DESPHON)

![AdvPL](https://img.shields.io/badge/Linguagem-AdvPL-blue)
![Protheus](https://img.shields.io/badge/ERP-Protheus-FF0000)
![MVC](https://img.shields.io/badge/Padrão-MVC-0077B6)
![Financeiro](https://img.shields.io/badge/Área-Contratos%2FFinanceiro-009688)

## 🌟 Descrição do Projeto

O `DESPHON` (Despesas e Honorários) é uma rotina customizada em **AdvPL/MVC** projetada para simplificar a gestão e o lançamento de despesas recorrentes baseadas em contratos (tabela `AAM`).

A principal inovação é a **estrutura de visualização avançada** que permite ao usuário gerenciar e somar o total de despesas por cliente/contrato em uma interface única.

### 🎯 Funcionalidades Chave

* **Geração Automática de Registros:** Cria registros na tabela customizada (`SZG`) para um determinado mês/ano, baseando-se nos contratos ativos (`AAM`). Isso facilita o lançamento posterior das despesas.
* **Visão em Múltiplos Níveis:** Conecta o período (`CTG`), os contratos (`AAM`), os clientes (`SA1`) e as despesas reais (`SZG`) em uma única tela.
* **Totalizador Dinâmico (`AddCalc`):** Calcula e exibe o somatório total das despesas (campo `ZG_VALOR`) em uma aba separada, fornecendo uma visão financeira instantânea por cliente.

---

## 🏗️ Arquitetura e Estrutura de Dados

A rotina `DESPHON` utiliza o padrão **MVC** para criar uma experiência de usuário eficiente e visualmente organizada, aproveitando recursos avançados de *layout*.

### 1. Hierarquia de Dados (`ModelDef`)

A estrutura de dados centraliza-se no período de lançamento e nos contratos.

| Nível | Tabela | Função |
| :--- | :--- | :--- |
| **Pai** | `CTG` | Período de Referência (Mês/Ano) |
| **Filho (Grid)** | `AAM` | Lista de Contratos Ativos |
| **Detalhe 1 (Fields)** | `SA1` | Detalhes do Cliente relacionado ao contrato |
| **Detalhe 2 (Grid)** | `SZG` | Lançamento das Despesas Reais (Customizada) |

### 2. Destaque Técnico: `AddCalc` (Consolidação em Tempo Real)

Utilizamos a função `oModel:AddCalc` para adicionar um campo calculado (`MD_DETAILAUX`) que executa a função de soma (`SUM`) sobre o campo `ZG_VALOR` da tabela de despesas (`SZGDETAIL`).

Este totalizador é exibido em uma aba separada do Grid, permitindo que o usuário visualize o total da despesa do cliente sem precisar exportar ou calcular manualmente.

advpl

// Adiciona o campo calculado de soma

**oModel:AddCalc('MD_DETAILAUX', 'AAMDETAIL', 'SZGDETAIL', 'ZG_VALOR', 'Total Despesas', 'SUM',,,)**

### 3. Layout Avançado (`ViewDef`)

A rotina emprega `CreateFolder` e `AddSheet` para organizar as informações complexas do lado direito da tela (Grid Principal):

* **Aba 1 (`ABA_FILHO01`):** Exibe os dados estáticos do cliente (`SA1`).
* **Aba 2 (`ABA_FILHO02`):** Exibe o total calculado das despesas (`MD_DETAILAUX`).

---

## 🚀 Como Utilizar (Instalação e Execução)

### 1. Pré-requisitos

* Ambiente Protheus com TOTVS Application Server.
* Tabela customizada `SZG` (Necessária para armazenar as despesas geradas).
* Cadastro de Contratos (`AAM`).

### 2. Instalação

1.  Baixe o arquivo `DespHon.PRW` deste repositório.
2.  Coloque o arquivo no seu diretório de fontes AdvPL.
3.  Compile o `DespHon.PRW` no seu ambiente Protheus.

### 3. Acesso

Acesse a rotina via menu padrão (ponto de entrada ou menu customizado), buscando pelo nome da função: **`DespHon`**.

### 4. Geração Inicial

Utilize a opção **"Gera Registro"** no menu (`u_GeraReg`) para criar os registros iniciais (`ZG_VALOR = 0`) para todos os contratos ativos no mês/ano atual na tabela `SZG`. Isso prepara o sistema para o lançamento das despesas.

---

## 🚀 Desenvolvido por FRPelissari