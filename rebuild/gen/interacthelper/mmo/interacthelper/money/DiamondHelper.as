// LATER: decompiled from the live interact/interacthelper (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.interacthelper.money
{
   import flash.display.InteractiveObject;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.text.TextField;
   import mmo.common.NumberUtil;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.changeable.ChangeableCollectionEvent;
   import mmo.interfaces.material.money.IMoneyService;
   import mmo.interfaces.material.money.MoneyType;
   
   public class DiamondHelper
   {
      
      private var _txtContent:*;
      
      private var _changeCallBack:Function;
      
      private var _moneyService:IMoneyService = ServiceContainer.getService(IMoneyService);
      
      public function DiamondHelper(param1:*, param2:Function = null)
      {
         super();
         this._txtContent = param1;
         this._changeCallBack = param2;
         if(this._txtContent == null)
         {
            return;
         }
         this.initHepler();
         this.refreshView();
      }
      
      private function dispose(param1:Event) : void
      {
         this._moneyService.removeEventListener(ChangeableCollectionEvent.onObjectPropertyChanged,this.onObjectPropertyChanged);
         InteractiveObject(this._txtContent).removeEventListener(Event.REMOVED_FROM_STAGE,this.dispose);
         this._moneyService = null;
         this._txtContent = null;
         this._changeCallBack = null;
      }
      
      private function initHepler() : void
      {
         this._moneyService.addEventListener(ChangeableCollectionEvent.onObjectPropertyChanged,this.onObjectPropertyChanged);
         InteractiveObject(this._txtContent).addEventListener(Event.REMOVED_FROM_STAGE,this.dispose);
      }
      
      private function onObjectPropertyChanged(param1:ChangeableCollectionEvent) : void
      {
         this.refreshView();
         if(this._changeCallBack != null)
         {
            this._changeCallBack.apply();
         }
      }
      
      private function refreshView() : void
      {
         if(this._txtContent is TextField)
         {
            TextField(this._txtContent).text = this.getMyDiamond() + "";
         }
         else
         {
            if(!(this._txtContent is MovieClip))
            {
               throw new Error("不知道txtContent是什么类型!");
            }
            NumberUtil.setNumMc(this._txtContent,this.getMyDiamond(),0);
         }
      }
      
      private function getMyDiamond() : int
      {
         return this._moneyService.getMoneyByMoneytpye(MoneyType.DIAMOND);
      }
   }
}

