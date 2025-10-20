import { LightningElement,api ,track } from 'lwc';
import getQuote from '@salesforce/apex/EcmQuotesClass.getQuotes';
import updateQuotes from '@salesforce/apex/EcmQuotesClass.updateQuotes';
import getStatus from '@salesforce/apex/EcmQuotesClass.getStatusList';
import getSuccessRate from '@salesforce/apex/EcmQuotesClass.getSuccessRate';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class Lwc_Quotes2 extends LightningElement {
    @api recordId;
    datatable = [];
    lcListOptions = [];
    newDatatable = [];
    showDataTable = false;
    draftValues = [];
    columns = [];
    showCombos = true;
    successRateOptions = [];
    comboSuccessRateValue = '';
    statusOptions = [];
    comboStatusValue = '';
    selectedRowsKey = [];

    /*columns = [
        { label: 'QuoteId', fieldName: 'QuoteId', editable: true },
        { label: 'TEst2', fieldName: 'TEst2', editable: true },
        { label: 'Type 2', fieldName: 'Type', editable: true },
        { label: 'Description', fieldName: 'Description', editable: true },
        { label: 'Cout', fieldName: 'Cout', type:'currency' ,editable: true },
        { label: 'Vendant', fieldName: 'Vendant', type: 'currency', editable: true },
    ];*/


    //come on load (executé au après le DOM)
    connectedCallback() {
        console.log('recordId : ', this.recordId);

       
        getQuote({ projectId: this.recordId })
        .then(result => { 
            //console.log("1 "+JSON.stringify(result))
            //console.log("1 "+JSON.stringify(result)+" 1.2 "+(result===null)+"  1.3 "+(result===undefined))
            if(result!==undefined && result!==null && result.length !== 0){
                //console.log("1.1 "+result)
                let filteredResults = this.filterQuotesByType(result);
                if(filteredResults.length !== 0){

                    this.buildHeaders(filteredResults)
                    this.filterHeaders()
                    this.datatable = filteredResults
                    this.showDataTable = true
                }
            }
        })

        getStatus()
        .then(result =>{
            //console.log("2 "+result)
            this.statusOptions = result;
        })

        getSuccessRate()
        .then(result =>{
            //console.log("3 "+result)
            this.successRateOptions = result;
        })
    }

    //change valeur combo status
    handleChangeStatus(event){
        let newStatus = event.detail.value;
        this.comboStatusValue = newStatus;
        //console.log(event)
    }

    //change valeur combo success
    handleChangeSuccess(event){
        let newSuccessRate = event.detail.value;
        this.comboSuccessRateValue = newSuccessRate;
        //console.log(event)
    }

    //refresh quotes
    handleClickRefresh(event){
        getQuote({ projectId: this.recordId })
            .then(result => { 
                this.columns = [];
                let filteredResults = this.filterQuotesByType(result);
                this.buildHeaders(filteredResults)
                this.filterHeaders()
                this.datatable = filteredResults
                this.showDataTable = true
        });
    }

    //click sur apply Status
    handleClickStatus(event){
        console.log(this.comboStatusValue)
        const selectedRowsKey = this.selectedRowsKey;
        console.log(Array.isArray(selectedRowsKey))
        console.log(selectedRowsKey[0].Calculated_QuoteLine)
        console.log(selectedRowsKey)
        const lenghtArray = selectedRowsKey.length;
        console.log(lenghtArray)
        for(let i = 0; i < lenghtArray; i++){
           // selectedRowsKey[index].Calculated_QuoteLine
           console.log("test:"+i)
           console.log("test:"+selectedRowsKey[i].Calculated_QuoteLine)
           console.log("test:"+selectedRowsKey[i].Calculated_QuoteNum)
           let indexOfQuote = this.datatable.findIndex(x => x.Calculated_QuoteLine === selectedRowsKey[i].Calculated_QuoteLine && x.Calculated_QuoteNum === selectedRowsKey[i].Calculated_QuoteNum);

            this.datatable[indexOfQuote].Calculated_Status = this.comboStatusValue;
            //console.log( indexOfQuote)
            //console.log( this.datatable[indexOfQuote])
            //this.dispatchEvent(new RefreshEvent());
        }
        this.saveTable();
    }

    //click sur apply Success
    handleClickSuccess(event){
        console.log(this.comboSuccessRateValue)
        const selectedRowsKey = this.selectedRowsKey;
        console.log(Array.isArray(selectedRowsKey))
        console.log(selectedRowsKey[0].Calculated_QuoteLine)
        console.log(selectedRowsKey.length)
        const lenghtArray = selectedRowsKey.length;
        console.log(lenghtArray)
        for(let i = 0; i < lenghtArray; i++){
            console.log("test:"+i)
           console.log("test:"+selectedRowsKey[i].Calculated_QuoteLine)
           console.log("test:"+selectedRowsKey[i].Calculated_QuoteNum)
           let indexOfQuote = this.datatable.findIndex(x => x.Calculated_QuoteLine === selectedRowsKey[i].Calculated_QuoteLine && x.Calculated_QuoteNum === selectedRowsKey[i].Calculated_QuoteNum);

            this.datatable[indexOfQuote].Calculated_Success = this.comboSuccessRateValue;
           // console.log( indexOfQuote)
           // console.log( this.datatable[indexOfQuote])
        }
        this.saveTable();
    }

    //lors de sélection de rows datatable
    rowSelection(event){
        //reset les clés
        this.selectedRowsKey = [];
        console.log(this.selectedRowsKey)
        //loop les rows selected
        console.log(event.detail.selectedRows)
        const selectedRows = event.detail.selectedRows;
        console.log(Array.isArray(selectedRows))
        console.log(selectedRows)
        for(const selectedRow of selectedRows){
            const quoteLine =  selectedRow.Calculated_QuoteLine
            const quoteNum =  selectedRow.Calculated_QuoteNum
            const keySet = {Calculated_QuoteLine:quoteLine,Calculated_QuoteNum:quoteNum};
            this.selectedRowsKey.push(keySet)
            //!!!!!ne pas enlever le log comportement bizzare si les variables des obj sont pas accédé ???!!!! proxy object error
            console.log(keySet.Calculated_QuoteLine+" "+keySet.Calculated_QuoteNum)
            //!!!!!ne pas enlever le log comportement bizzare si les variables des obj sont pas accédé ???!!!!
            
        }

        console.log("end:"+JSON.stringify(this.selectedRowsKey))
    }

    //action datatable
    /*handleactionrow(event){
        //html sur datatable  onrowaction={handleactionrow}
        console.log('test')
        let actionName = event.detail.action.name;
        this.globalRow = event.detail.row;

        switch (actionName){
            
            case 'status':
                this.lineIndex = this.datatable.findIndex(x => x.Calculated_QuoteLine === this.globalRow.Calculated_QuoteLine && x.Calculated_QuoteNum === this.globalRow.Calculated_QuoteNum)
                console.log('index ' + this.lineIndex)
                //console.log('data in veiw '  +JSON.stringify(this.data))
                this.showSatusPopup = true;
        }
    }*/

    //construit les entêtes
    buildHeaders(data){
        if(data.length > 0){
            let row = data[0];

            var keys = Object.keys(row);
            console.log(row)
            for (let key of keys){
                let headerTmp = { label: '', fieldName: '', editable: false, initialWidth: 1}

                const newName = key.substring(key.indexOf("_") + 1);
                headerTmp.label = newName;

                headerTmp.fieldName = key;
            
                if(key == "Calculated_LineDesc"){
                    headerTmp.editable = false;
                    headerTmp.type = 'text';
                    headerTmp.initialWidth = 150
                }

                if(key == "ProjectMain_UD_SFStatus_c"){
                    headerTmp.editable = false;
                    headerTmp.type = 'text';
                    headerTmp.initialWidth = 150
                    headerTmp.label = 'Opportunity Status'
                }

                //les champs éditable
                if(key == "UDCodes_CodeDesc"  ){
                    headerTmp.editable = false;
                    headerTmp.type = 'text';
                    headerTmp.initialWidth = 150
                    headerTmp.label = 'ECM Status'
                }

                if(key == "Calculated_Success"){
                    headerTmp.editable = false;
                    headerTmp.type = 'text';
                    headerTmp.initialWidth = 150
                    headerTmp.label += ' %'
                    //{ label: '',type:'button-icon' ,initialWidth:30,typeAttributes:{iconName:'action:delete',name:'delete',variant:'border-filled',size:'xx-small' }},
                }

                if( key == "Calculated_PartNum"){
                    headerTmp.initialWidth = 150
                }

                if(key == "ProjectMain_EndDate"){
                    headerTmp.editable = true;
                    headerTmp.type = 'date';
                }

                //cacher les colonnes
                if(key == "ProjectMain_Company"){
                    headerTmp.hideLabel = true;
                    headerTmp.label = ' ';
                    headerTmp.cellAttributes= {
                        style: 'visibility: hidden;',
                    };
                }

                if(key == "Calculated_QuoteNum"){
                    headerTmp.hideLabel = true;
                    headerTmp.label = ' ';
                    headerTmp.cellAttributes= {
                        style: 'visibility: hidden;',
                    };
                }

                if(key == "Calculated_QuoteLine"){
                    headerTmp.hideLabel = true;
                    headerTmp.label = ' ';
                    headerTmp.cellAttributes= {
                        style: 'visibility: hidden;',
                    };
                }

                if(key == "ProjectMain_ProjectID"){
                    headerTmp.hideLabel = true;
                    headerTmp.label = ' ';
                    headerTmp.cellAttributes= {
                        style: 'visibility: hidden;',
                    };
                }

                if(key == "Calculated_QuoteType"){
                    headerTmp.hideLabel = true;
                    headerTmp.label = ' ';
                    headerTmp.cellAttributes= {
                        style: 'visibility: hidden;',
                    };
                }

                if(key == "Calculated_Type"){
                    headerTmp.hideLabel = true;
                    headerTmp.label = ' ';
                    headerTmp.cellAttributes= {
                        style: 'visibility: hidden;',
                    };
                }
                //cacher les colonnes

                //ne pas rien faire avec c'est champs
                if(key == "RowMod" || key == "RowIdent" || key == "SysRowID"){
                    return null;
                }

                this.columns.push(headerTmp);
            }

        }else{
            this.showToast(result,'success','No quotes')
        }

    }

    //filtre les champs à afficher
    filterHeaders(){
        //liste des headers à garder
        let listOfHeaders = ["Calculated_QuoteType","Calculated_Type","Calculated_PartNum","UDCodes_CodeDesc","Calculated_Success","ProjectMain_Company","Calculated_QuoteNum","Calculated_QuoteLine","ProjectMain_ProjectID","Calculated_LineDesc","ProjectMain_UD_SFStatus_c"];

        this.columns = this.columns.filter(col => listOfHeaders.includes(col.fieldName));
    }

    //filtre les quotes par type 
    filterQuotesByType(quotes){
        let quotesRet = [];
        for(let quote of quotes){
            //garde tout sauf main
            if(quote.Calculated_Type  != "Main" ){
                quotesRet.push(quote);
            }
        }
        return quotesRet;
    }

    saveData(event) {
        console.log('event str : ', JSON.stringify(event.detail));
        console.log('event : ', event.details);
        console.log('data : ', this.datatable);
        const records2 = event.detail
        const newRecords = event.detail.draftValues
        console.log('records : ', newRecords);
        console.log('records2 : ', records2);


        saveTable();
    }

    saveTable(){
        this.newDatatable = this.datatable;

        //modifier la nouvelle table 
        /*for(let draftValue of newRecords){
            let rowID = draftValue.QuoteId;
            let rowNum = rowID.substring(rowID.indexOf("-") + 1);
            let numericRowNum = parseInt(rowNum, 10);

            for(let draftValueKeys of Object.keys(draftValue)){
                //si n'est pas quote id change la valeur
                if(draftValueKeys != "QuoteId"){
                    this.newDatatable[numericRowNum][draftValueKeys] = draftValue[draftValueKeys];
                }
            }
        }*/

        console.log('DataTable : ', this.datatable);
        console.log('NewDatatable : ', this.newDatatable);

        updateQuotes({ quoteInfo: this.newDatatable })
            .then(result => { 
            
                if (result == 'Success') {
                    this.showToast(result,'success','Succefully updated')
                    //quand réussi on refresh data
                    //this.toggle();
                    getQuote({ projectId: this.recordId })
                        .then(result => { 
                            if(result!==undefined && result!==null && result.length !== 0){
                                this.columns = [];
                                let filteredResults = this.filterQuotesByType(result);
                                this.buildHeaders(filteredResults)
                                this.filterHeaders()
                                this.datatable = filteredResults
                                this.showDataTable = true
                            }

                    });
                    //this.toggle();    
                }
                else {
                    this.showToast(result,'error','Error on Update')
                }
            
            })
    }

    

    
    showToast(message,variant,title) {
        const event = new ShowToastEvent({
            title: title,
            message:message,
            variant : variant,
        });
        this.dispatchEvent(event);
    }

}