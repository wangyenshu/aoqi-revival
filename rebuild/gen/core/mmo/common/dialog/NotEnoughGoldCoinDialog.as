// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.dialog
{
   import mmo.common.dialog.common.CommonDialogBase;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.commonhud.ICommonHud;
   
   public class NotEnoughGoldCoinDialog extends CommonDialogBase
   {
      
      private static const URL_NAME:String = "library_res/common_res_notenoughgoldcoin";
      
      private static const CLS_NAME:String = "mmo.common.dialog.NotEnoughGoldCoinDialog_Res";
      
      private var _callBack:Function;
      
      private var _jumpEnabled:Boolean;
      
      public function NotEnoughGoldCoinDialog(param1:Function = null, param2:Boolean = true)
      {
         this._callBack = param1;
         this._jumpEnabled = param2;
         super(URL_NAME,CLS_NAME);
      }
      
      override protected function initComponents() : void
      {
         super.initComponents();
         this.setVisible("btnStrategy",this._jumpEnabled);
      }
      
      override protected function addListeners() : void
      {
         super.addListeners();
         this.regClickFunc("btnStrategy",this.onClickStrategy);
      }
      
      private function onClickStrategy() : void
      {
         this.onClickClose();
         ServiceContainer.tryGetService(ICommonHud,function(param1:ICommonHud, param2:Object):void
         {
            param1.showHudPanel("bqjinbi");
         });
      }
      
      override protected function onClickClose() : void
      {
         this.close();
         if(this._callBack != null)
         {
            this._callBack.apply();
         }
      }
   }
}

