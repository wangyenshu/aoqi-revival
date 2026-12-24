// LATER: decompiled from the live aoqiguide/aoqiguideservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.aoqiguide.ui
{
   import flash.display.Sprite;
   import flash.utils.getDefinitionByName;
   import mmo.common.utils.panel.helper.ClickHelper;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   
   public class PanelBase
   {
      
      protected var panel:Sprite;
      
      private var clickHelper:ClickHelper;
      
      public function PanelBase(param1:String)
      {
         super();
         var _loc2_:Class = getDefinitionByName(param1) as Class;
         this.panel = new _loc2_() as Sprite;
      }
      
      protected function initPanel() : void
      {
         this.clickHelper = new ClickHelper(this.panel);
         this.clickHelper.regClickFunc("btnClose",this.onCloseClick);
      }
      
      protected function regClickListener(param1:String, param2:Function) : void
      {
         this.clickHelper.regClickFunc(param1,param2);
      }
      
      protected function regRegexListener(param1:*, param2:Function) : void
      {
         this.clickHelper.regRegexFunc(param1,param2);
      }
      
      protected function onCloseClick() : void
      {
         this.dismiss();
      }
      
      public function show() : void
      {
         this.initPanel();
         this.addToStage();
      }
      
      public function dismiss() : void
      {
         this.removeFromStage();
      }
      
      protected function addToStage() : void
      {
         ModalDialogManager.getInstance().addModalDialogWithChangLayer(this.panel);
      }
      
      private function removeFromStage() : void
      {
         ModalDialogManager.getInstance().removeModalDialog(this.panel);
      }
   }
}

