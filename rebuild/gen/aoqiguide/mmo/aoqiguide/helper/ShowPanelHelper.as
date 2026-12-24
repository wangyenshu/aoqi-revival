// LATER: decompiled from the live aoqiguide/aoqiguideservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.aoqiguide.helper
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.geom.Point;
   import mmo.aoqiguide.AoqiGuideManager;
   import mmo.common.dialog.NewDialogWithCallback;
   import mmo.common.utils.panel.helper.ClickHelper;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.interacthelper.IInteractHelper;
   import mmo.play.scene.SceneManager;
   
   public class ShowPanelHelper
   {
      
      private static var _instance:ShowPanelHelper;
      
      private var interactHelper:IInteractHelper = ServiceContainer.getService(IInteractHelper) as IInteractHelper;
      
      public function ShowPanelHelper()
      {
         super();
      }
      
      public static function get instance() : ShowPanelHelper
      {
         if(_instance == null)
         {
            _instance = new ShowPanelHelper();
         }
         return _instance;
      }
      
      public function showPanel(param1:Sprite, param2:Function = null, param3:Function = null) : void
      {
         var _loc4_:ClickHelper = new ClickHelper(param1);
         _loc4_.regRegexFunc("btnGo_*",this.onGo,null,[param1]);
         NewDialogWithCallback.showCustomDialog(param1,param2,param2);
      }
      
      private function onGo(param1:String, param2:DisplayObject) : void
      {
         ModalDialogManager.getInstance().removeModalDialog(param2);
         var _loc3_:Array = param1.split("_");
         if(_loc3_.length > 2)
         {
            this.interactHelper.addGuideArrow(_loc3_[1],new Point(parseFloat(_loc3_[2]),parseFloat(_loc3_[3])),parseFloat(_loc3_[4]));
         }
         AoqiGuideManager.instance.dismissMainPanel();
         SceneManager.getInstance().loadScene(_loc3_[1]);
      }
   }
}

