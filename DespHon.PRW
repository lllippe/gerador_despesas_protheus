#include 'protheus.ch'
#include 'FWMBROWSE.ch'
#include 'FWMVCDEF.ch'
#INCLUDE "TOPCONN.CH"

User Function DespHon()
Local aArea   := GetArea()
Local oBrowse := Nil
Local cMonth  := Strzero(Month(dDataBase),2)
Local cYear   := cValToChar(Year(dDataBase))
//Local cFunBkp := FunName()

//SetFunName("DSPHN")

oBrowse := FWMBrowse():New()
oBrowse:SetAlias("CTG")
oBrowse:SetOnlyFields({'CTG_DTINI', 'CTG_DTFIM'})

oBrowse:SetDescription("Período")
oBrowse:SetFilterDefault("CTG_EXERC == '"+cYear+"' .AND. CTG_PERIOD == '"+cMonth+"'")
oBrowse:Activate()

//SetFunName(cFunBkp)

RestArea(aArea)
Return

Static Function MenuDef()

Local aRotina := {}

ADD OPTION aRotina TITLE "Visualizar"        ACTION "VIEWDEF.DespHon"      OPERATION 2 ACCESS 0
ADD OPTION aRotina TITLE "Alterar"           ACTION "VIEWDEF.DespHon"      OPERATION 4 ACCESS 0
ADD OPTION aRotina TITLE "Gera Registro"     ACTION "u_GeraReg"            OPERATION 9 ACCESS 0

Return aRotina

Static Function ModelDef()
Local oModel   := Nil
Local oStPai   := FWFormStruct(1,'CTG',,)
Local oStFilho := FWFormStruct(1,'AAM',,)
Local oStNeto  := FWFormStruct(1,'SA1',,)
Local oStNeto1 := FWFormStruct(1,'SZG',,)
Local aAAMREL  := {}
Local aSA1REL  := {}
Local aSZGREL  := {}
Local cMonth   := Strzero(Month(dDataBase),2)
Local cYear    := cValToChar(Year(dDataBase))

oStNeto1:SetProperty('ZG_CODCLI', MODEL_FIELD_INIT,FwBuildFeature(STRUCT_FEATURE_INIPAD,'u_dsphon()'))
oStNeto1:SetProperty('ZG_LOJCLI', MODEL_FIELD_INIT,FwBuildFeature(STRUCT_FEATURE_INIPAD,'u_dsphon1()'))
oStNeto1:SetProperty('ZG_CODPRO', MODEL_FIELD_INIT,FwBuildFeature(STRUCT_FEATURE_INIPAD,'u_dsphon2()'))
oStNeto1:SetProperty('ZG_PERIOD', MODEL_FIELD_INIT,FwBuildFeature(STRUCT_FEATURE_INIPAD,'u_dsphon3()'))
oStNeto1:SetProperty('ZG_ANO', MODEL_FIELD_INIT,FwBuildFeature(STRUCT_FEATURE_INIPAD,'u_dsphon4()'))
oStNeto1:SetProperty('ZG_PRODUT', MODEL_FIELD_INIT,FwBuildFeature(STRUCT_FEATURE_INIPAD,'u_dsphon5()'))
oStFilho:SetProperty("AAM_CLIENT", MVC_VIEW_ORDEM, "1")

//Criando o modelo e os relacionamentos
oModel := MPFormModel():New('DESPHN')
oModel:AddFields('CTGMASTER',/*cOwner*/,oStPai,/*bPre*/,/*bPos*/,/*bLoad*/)
oModel:AddGrid('AAMDETAIL','CTGMASTER',oStFilho,/*bLinePre*/,/*bLinePost*/,/*bPre - GridInteiro*/,/*bPos - Grid Inteiro*/,/*bLoad*/)
oModel:AddFields('SA1DETAIL','AAMDETAIL',oStNeto,/*bLinePre*/, /*bLinePost*/,/*bPre - GridInteiro*/,/*bPos - Grid Inteiro*/,/*bLoad*/)
oModel:AddGrid('SZGDETAIL','AAMDETAIL',oStNeto1,/*bLinePre*/,/*bLinePost*/,/*bPre - GridInteiro*/,/*bPos - Grid Inteiro*/,/*bLoad*/)
//oModel:GetModel('SZGDETAIL'):SetLoadFilter({{"ZG_PERIOD",cMonth}})
oModel:GetModel('SZGDETAIL'):SetLoadFilter(," ZG_PERIOD = '" + cMonth + "' AND ZG_ANO = '" + cYear + "' ")

oModel:AddCalc('MD_DETAILAUX', 'AAMDETAIL', 'SZGDETAIL', 'ZG_VALOR', 'Total Despesas', 'SUM',,,)

//Fazendo os relacionamentos pai e filho
aAdd(aAAMREL,{'AAM_FILIAL','CTG_FILIAL'})
aAdd(aAAMREL,{'AAM_STATUS','CTG_STATUS'})

//Relacionamento de filhos e neto
aAdd(aSA1REL,{'A1_FILIAL','AAM_FILIAL'})
aAdd(aSA1REL,{'A1_COD','AAM_CODCLI'})
aAdd(aSA1REL,{'A1_LOJA','AAM_LOJA'})

aAdd(aSZGREL,{'ZG_FILIAL','A1_FILIAL'})
aAdd(aSZGREL,{'ZG_CODCLI','AAM_CODCLI'})
aAdd(aSZGREL,{'ZG_LOJCLI','AAM_LOJA'})

oModel:SetRelation('AAMDETAIL',aAAMREL,AAM->(indexKey(5)))
oModel:SetPrimaryKey({})

oModel:SetRelation('SA1DETAIL',aSA1REL,SA1->(IndexKey(1)))
oModel:SetPrimaryKey({})

oModel:SetRelation('SZGDETAIL',aSZGREL,SZG->(IndexKey(1)))
oModel:SetPrimaryKey({})

//Setar descrições
oModel:SetDescription('Painel de Despesas')
oModel:GetModel('CTGMASTER'):SetDescription('Período')
oModel:GetModel('AAMDETAIL'):SetDescription('Contratos')
oModel:GetModel('SA1DETAIL'):SetDescription('Clientes')
oModel:GetModel('SZGDETAIL'):SetDescription('Despesas')
oModel:GetModel('MD_DETAILAUX'):SetDescription('Aba 1')

Return oModel

Static Function ViewDef()
Local oView    := Nil
Local nFor     := 0
Local oModel   := FWLoadModel('DespHon')
Local oStPai   := FWFormStruct(2,'CTG')
Local oStFilho := FWFormStruct(2,'AAM')
Local oStNeto  := FWFormStruct(2,'SA1')
Local oStNeto1 := FWFormStruct(2,'SZG')
Local oStruAUX := FwCalcStruct(oModel:GetModel('MD_DETAILAUX'))

//Criar a View
oView := FWFormView():New() 
oView:SetModel(oModel)

//Adicionar os campos do cabeçalho e o Grid dos Filho e Neto
oView:AddField('VIEW_CTG',oStPai,'CTGMASTER')
oView:AddGrid('VIEW_AAM',oStFilho,'AAMDETAIL')
oView:AddField('VIEW_SA1',oStNeto,'SA1DETAIL')
oView:AddGrid('VIEW_SZG',oStNeto1,'SZGDETAIL')
oView:AddField('VW_DETAILAUX',oStruAUX,'MD_DETAILAUX')

//Setando o dimensionamento dos boxes
oView:CreateHorizontalBox('CABEC',0)
oView:CreateHorizontalBox('GRID',100)

oView:CreateVerticalBox('ESQINTEIR', 28, 'GRID')
oView:CreateVerticalBox('DIRINTEIR', 72, 'GRID' )

oView:CreateHorizontalBox('INTCIMA',50, 'DIRINTEIR')
oView:CreateHorizontalBox('INTBAIXO',50, 'DIRINTEIR')

oView:CreateFolder('PASTA_FILHOS', 'INTBAIXO')
oView:AddSheet('PASTA_FILHOS', 'ABA_FILHO01', "Cliente")
oView:AddSheet('PASTA_FILHOS', 'ABA_FILHO02', "Total Despesas")

oView:CreateHorizontalBox('ITENS_FILHO01', 100,,, 'PASTA_FILHOS', 'ABA_FILHO01' )
oView:CreateHorizontalBox('ITENS_FILHO02', 100,,, 'PASTA_FILHOS', 'ABA_FILHO02' )

//Amarrar View com os boxes
oView:SetOwnerView('VIEW_CTG','CABEC')
oView:SetOwnerView('VIEW_AAM','ESQINTEIR')
oView:SetOwnerView('VIEW_SZG','INTCIMA')
oView:SetOwnerView('VIEW_SA1', 'ITENS_FILHO01')
oView:SetOwnerView('VW_DETAILAUX', 'ITENS_FILHO02')

//Habilitar os títulos
oView:EnableTitleView('VIEW_CTG','Painel de Notas')
oView:EnableTitleView('VIEW_AAM','Clientes')
oView:EnableTitleView('VIEW_SZG','Despesas')

//Removendo os campos
aAux  := oStFilho:GetFields()

aAux1 := ACLONE(aAux)

For nFor := 1 to Len(aAux1)

    If !Alltrim(aAux1[nFor][1]) $ "AAM_CONTRT;AAM_CLIENT;"

        oStFilho:RemoveField(aAux1[nFor][1])
    
    Endif

Next nFor

aAux  := oStNeto1:GetFields()

aAux1 := ACLONE(aAux)

For nFor := 1 to Len(aAux1)

    If !Alltrim(aAux1[nFor][1]) $ "ZG_CODCLI;ZG_LOJCLI;ZG_CODPRO;ZG_PERIOD;ZG_PRODUT;ZG_VALOR;ZG_ANO;"
        
        oStNeto1:RemoveField(aAux1[nFor][1])
    
    Endif

Next nFor

Return oView

User Function dsphon()
Local oModelPad := FwModelActivate()
Local oModelGrid:= oModelPad:GetModel('AAMDETAIL')
Local nLinha    := oModelGrid:nLine
Local cCodCli   := ""

    cCodCli := oModelGrid:GetValue("AAM_CODCLI",nLinha)

Return cCodCli

User Function dsphon1()
Local oModelPad := FwModelActivate()
Local oModelGrid:= oModelPad:GetModel('AAMDETAIL')
Local nLinha    := oModelGrid:nLine
Local cCodCli   := ""

    cCodCli := oModelGrid:GetValue("AAM_LOJA",nLinha)

Return cCodCli

User Function dsphon2()
Local oModelPad := FwModelActivate()
Local oModelGrid:= oModelPad:GetModel('AAMDETAIL')
Local nLinha    := oModelGrid:nLine
Local cCodCli   := ""

    cCodCli := oModelGrid:GetValue("AAM_CLIENT",nLinha)

Return cCodCli

User Function dsphon3()
Local cPeriod := Strzero(Month(dDataBase),2)

Return cPeriod

User Function dsphon4()
Local cPeriod := cValToChar(Year(dDataBase))

Return cPeriod

User Function dsphon5()
Local cProdut := "SEM DESPESAS"

Return cProdut

User Function GeraReg()
Local cMonth  := Strzero(Month(dDataBase),2)
Local cYear   := cValToChar(Year(dDataBase))
Local nTotal  := 0

cQuery := "select ZG_CODCLI "
cQuery += "from "+retsqlname("SZG")+" "
cQuery += "Where ZG_PERIOD = '" + cMonth + "' AND ZG_ANO ='" + cYear + "' AND D_E_L_E_T_ = ''"
   
If Select("TSD1") > 0
   DbSelectArea("TSD1")
   DbCloseArea()
Endif

TCQUERY cQuery NEW ALIAS "TSD1"
Count To nTotal
    
DbSelectArea("TSD1")
TSD1->(DbGoTop())

If nTotal > 0

    MsgAlert("Período já gerado !")

else

    cQuery := "select AAM_CODCLI, AAM_LOJA, AAM_CLIENT, AAM_LOJENT "
    cQuery += "from "+retsqlname("AAM")+" "
    cQuery += "Where D_E_L_E_T_ = ''"
    
    If Select("TSD2") > 0
    DbSelectArea("TSD2")
    DbCloseArea()
    Endif

    TCQUERY cQuery NEW ALIAS "TSD2"
        
    DbSelectArea("TSD2")
    TSD2->(DbGoTop())

    While !TSD2->(EOF())

        If Reclock("SZG",.T.)
            SZG->ZG_FILIAL := XFILIAL("SZG")
            SZG->ZG_CODCLI := TSD2->AAM_CODCLI
            SZG->ZG_LOJCLI := TSD2->AAM_LOJA
            SZG->ZG_CODPRO := TSD2->AAM_CLIENT
            SZG->ZG_PERIOD := cMonth
            SZG->ZG_PRODUT := 'SEM DESPESAS'
            SZG->ZG_VALOR  := 0
            SZG->ZG_ANO    := cYear
            SZG->(MsUnlock())
        endif

        TSD2->( dbSkip() )

    Enddo

    MsgAlert("Registros do mês " + cMonth + "/" + cYear + " gerados com sucesso!")

Endif

Return
