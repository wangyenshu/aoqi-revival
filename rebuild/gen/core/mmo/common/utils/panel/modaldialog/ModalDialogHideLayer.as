// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.panel.modaldialog
{
   import flash.display.Sprite;
   import mmo.loader.layer.LayerManager;
   
   public class ModalDialogHideLayer
   {
      
      private static var _instance:ModalDialogHideLayer;
      
      private static var hideLayerArray:Array = [];
      
      private var layerMap:Object = {
         "BaseLayer":[LayerManager.getBaseApp(),LayerManager.getBaseControl(),LayerManager.getBaseIcons(),LayerManager.getBaseScene()],
         "FightingLayer":[LayerManager.getFightingControl(),LayerManager.getFightingScene()],
         "MovieLayer":[]
      };
      
      public function ModalDialogHideLayer()
      {
         super();
      }
      
      public static function getInstance() : ModalDialogHideLayer
      {
         if(_instance == null)
         {
            _instance = new ModalDialogHideLayer();
         }
         return _instance;
      }
      
      public function hideLayer(param1:String) : void
      {
         var _loc4_:Sprite = null;
         if(hideLayerArray.indexOf(param1) != -1)
         {
            return;
         }
         hideLayerArray.push(param1);
         var _loc2_:Array = this.layerMap[param1];
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_.length)
         {
            _loc4_ = _loc2_[_loc3_] as Sprite;
            _loc4_.y += 1000;
            _loc3_++;
         }
         LayerManager.instance.dispatchHide();
      }
      
      public function showLayer(param1:String) : void
      {
         var _loc5_:Sprite = null;
         var _loc2_:int = hideLayerArray.indexOf(param1);
         if(_loc2_ == -1)
         {
            return;
         }
         hideLayerArray.splice(_loc2_,1);
         var _loc3_:Array = this.layerMap[param1];
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc5_ = _loc3_[_loc4_] as Sprite;
            _loc5_.y -= 1000;
            _loc4_++;
         }
         LayerManager.instance.dispatchShow();
      }
   }
}

