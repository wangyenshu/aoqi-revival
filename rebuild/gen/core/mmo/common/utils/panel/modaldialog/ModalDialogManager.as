// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.panel.modaldialog
{
   import com.fairygui.GObject;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.EventDispatcher;
   import flash.geom.Rectangle;
   import mmo.common.AlignType;
   import mmo.common.DisplayUtil;
   import mmo.common.utils.panel.PanelEvent;
   import mmo.loader.LoaderContainer;
   import mmo.loader.SceneDomain;
   import mmo.loader.common.datastructures.HashMap;
   import mmo.loader.layer.LayerManager;
   
   public class ModalDialogManager extends EventDispatcher
   {
      
      private static var _instance:ModalDialogManager;
      
      private var _mcArrayMap:HashMap;
      
      private const layerArray:Array = [LayerManager.BASE_LAYER,LayerManager.FIGHTING_LAYER,LayerManager.MOVIE_LAYER];
      
      public function ModalDialogManager()
      {
         super();
         this._mcArrayMap = new HashMap();
      }
      
      public static function getInstance() : ModalDialogManager
      {
         if(_instance == null)
         {
            _instance = new ModalDialogManager();
         }
         return _instance;
      }
      
      public function addModalDialog(param1:*, param2:int = 4, param3:int = 0, param4:Boolean = true, param5:int = 0, param6:int = 0, param7:Boolean = false, param8:Boolean = false) : Boolean
      {
         var _loc9_:Object = {
            "window":param1,
            "needChangeContainer":false
         };
         dispatchEvent(new PanelEvent(PanelEvent.ADD_THE_VERY_BEGINNING,_loc9_));
         if(Boolean(_loc9_["needChangeContainer"]))
         {
            return false;
         }
         var _loc10_:Array = [LayerManager.getBaseTop(),LayerManager.getFightingTop(),LayerManager.getMovieLayer()];
         if(param1 is GObject)
         {
            param1 = GObject(param1).displayObject;
         }
         if(this.getModalDialogContainer(param1) != null)
         {
            return false;
         }
         this.alignWindow(param1,param2,param5,param6);
         var _loc11_:String = LayerManager.getCurrentLayer();
         ModalDialogBackground.getInstance().removeBackground(_loc11_,param4);
         if(!param8)
         {
            this.updateBackgroundCopyStage(_loc11_);
         }
         if(param7)
         {
            ModalDialogHideLayer.getInstance().hideLayer(_loc11_);
         }
         this.moveAwayOtherWindow(_loc11_,param7);
         this.deactivateOtherWindow(_loc11_);
         var _loc12_:ModalDialogContainer = new ModalDialogContainer(param1,_loc11_,param4,param7);
         Sprite(_loc10_[this.layerArray.indexOf(_loc11_)]).addChild(_loc12_);
         var _loc13_:Array = this.mcArrayMapAddDialog(_loc11_,_loc12_);
         if(_loc13_.length == 1)
         {
            this.disableLayers();
         }
         _loc12_.panelAdded();
         SceneDomain.instance.resetWindowLayerState(true);
         return true;
      }
      
      public function addModalDialogWithChangLayer(param1:*, param2:int = 4, param3:int = 0, param4:Boolean = true, param5:int = 0, param6:int = 0) : Boolean
      {
         return this.addModalDialog(param1,param2,param3,param4,param5,param6,true);
      }
      
      public function removeModalDialog(param1:*, param2:int = 2) : Boolean
      {
         var _loc6_:Boolean = false;
         if(param1 is GObject)
         {
            param1 = GObject(param1).displayObject;
         }
         var _loc3_:ModalDialogContainer = this.getModalDialogContainer(param1);
         if(_loc3_ == null)
         {
            return false;
         }
         var _loc4_:Boolean = this.removeFromMcArrayAndCheakIsInFront(_loc3_);
         var _loc5_:Array = this._mcArrayMap.getValue(_loc3_.layerName);
         _loc3_.dispose();
         if(_loc3_.autoChangeLayer)
         {
            _loc6_ = this.moveBackOtherWindowAndUpdateCopyStage(_loc5_);
            if(!_loc6_)
            {
               ModalDialogHideLayer.getInstance().showLayer(_loc3_.layerName);
            }
         }
         this.activateOtherWindow(_loc5_);
         if(_loc5_.length != 0)
         {
            this.nextModalDialogAddBackground(_loc4_,_loc5_,_loc3_);
         }
         else
         {
            this.enableLayers();
            SceneDomain.instance.resetWindowLayerState(false);
         }
         return true;
      }
      
      public function clearAll() : void
      {
         var _loc2_:String = null;
         var _loc3_:Array = null;
         var _loc4_:int = 0;
         var _loc5_:ModalDialogContainer = null;
         dispatchEvent(new PanelEvent(PanelEvent.CLEAR_ALL_CALL));
         var _loc1_:int = 0;
         while(_loc1_ < this.layerArray.length)
         {
            _loc2_ = this.layerArray[_loc1_];
            _loc3_ = this._mcArrayMap.getValue(_loc2_);
            if(_loc3_ != null)
            {
               _loc4_ = 0;
               while(_loc4_ < _loc3_.length)
               {
                  _loc5_ = _loc3_[_loc4_];
                  _loc5_.dispose();
                  _loc4_++;
               }
            }
            _loc3_ = null;
            ModalDialogHideLayer.getInstance().showLayer(_loc2_);
            _loc1_++;
         }
         this.enableLayers();
         this.dispose();
         dispatchEvent(new PanelEvent(PanelEvent.CLEAR_ALL_DONE));
      }
      
      public function hasModalDialog() : Boolean
      {
         var _loc2_:String = null;
         var _loc3_:Array = null;
         var _loc1_:int = 0;
         while(_loc1_ < this.layerArray.length)
         {
            _loc2_ = this.layerArray[_loc1_];
            _loc3_ = this._mcArrayMap.getValue(_loc2_);
            if(_loc3_ != null && _loc3_.length != 0)
            {
               return true;
            }
            _loc1_++;
         }
         return false;
      }
      
      public function updateCopyStage(param1:DisplayObject) : Boolean
      {
         var _loc2_:ModalDialogContainer = this.getModalDialogContainer(param1);
         if(_loc2_ == null)
         {
            return false;
         }
         _loc2_.updateCopyStageSprite();
         return true;
      }
      
      private function nextModalDialogAddBackground(param1:Boolean, param2:Array, param3:ModalDialogContainer) : void
      {
         var _loc5_:ModalDialogContainer = null;
         if(!param1)
         {
            return;
         }
         var _loc4_:int = param2.length - 1;
         while(_loc4_ >= 0)
         {
            _loc5_ = param2[_loc4_];
            if(_loc5_.isGrayBackground == param3.isGrayBackground)
            {
               _loc5_.addBackground();
               break;
            }
            _loc4_--;
         }
      }
      
      private function getModalDialogContainer(param1:DisplayObject) : ModalDialogContainer
      {
         var _loc3_:String = null;
         var _loc4_:Array = null;
         var _loc5_:int = 0;
         var _loc6_:ModalDialogContainer = null;
         var _loc2_:int = 0;
         for(; _loc2_ < this.layerArray.length; _loc2_++)
         {
            _loc3_ = this.layerArray[_loc2_];
            _loc4_ = this._mcArrayMap.getValue(_loc3_);
            if(_loc4_ != null)
            {
               _loc5_ = 0;
               while(_loc5_ < _loc4_.length)
               {
                  _loc6_ = _loc4_[_loc5_];
                  if(param1 == _loc6_.mov)
                  {
                     return _loc6_;
                  }
                  _loc5_++;
               }
            }
         }
         return null;
      }
      
      private function alignWindow(param1:DisplayObject, param2:int, param3:int, param4:int) : void
      {
         DisplayUtil.align(param1,new Rectangle(0,0,LoaderContainer.stageWidth,LoaderContainer.stageHeight),param2);
         if(param2 == AlignType.NONE)
         {
            param1.x = param3;
            param1.y = param4;
         }
      }
      
      private function moveAwayOtherWindow(param1:String, param2:Boolean) : void
      {
         var _loc5_:ModalDialogContainer = null;
         if(!param2)
         {
            return;
         }
         var _loc3_:Array = this._mcArrayMap.getValue(param1);
         if(_loc3_ == null)
         {
            return;
         }
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc5_ = _loc3_[_loc4_];
            _loc5_.moveAway();
            _loc4_++;
         }
      }
      
      private function updateBackgroundCopyStage(param1:String) : void
      {
         this.dispatchEvent(new PanelEvent(PanelEvent.BEFORE_PRINT_SCREEN));
         var _loc2_:Array = this._mcArrayMap.getValue(param1);
         if(_loc2_ == null || _loc2_.length == 0)
         {
            ModalDialogCopyStage.instance.updateBackgroundCopyStage();
         }
         this.dispatchEvent(new PanelEvent(PanelEvent.AFTER_PRINT_SCREEN));
      }
      
      private function mcArrayMapAddDialog(param1:String, param2:ModalDialogContainer) : Array
      {
         var _loc3_:Array = this._mcArrayMap.getValue(param1);
         if(_loc3_ == null)
         {
            _loc3_ = [];
            this._mcArrayMap.add(param1,_loc3_);
         }
         _loc3_.push(param2);
         return _loc3_;
      }
      
      private function removeFromMcArrayAndCheakIsInFront(param1:ModalDialogContainer) : Boolean
      {
         var _loc5_:int = 0;
         var _loc2_:String = param1.layerName;
         var _loc3_:Array = this._mcArrayMap.getValue(_loc2_);
         var _loc4_:Boolean = false;
         if(_loc3_ != null)
         {
            _loc5_ = _loc3_.indexOf(param1);
            if(_loc5_ != -1)
            {
               if(_loc5_ == _loc3_.length - 1)
               {
                  _loc4_ = true;
               }
               _loc3_.splice(_loc5_,1);
               return _loc4_;
            }
            throw new Error("ModalDialogManager.removeFromMcArrayAndCheakIsInFront error");
         }
         throw new Error("ModalDialogManager.removeFromMcArrayAndCheakIsInFront error null");
      }
      
      private function moveBackOtherWindowAndUpdateCopyStage(param1:Array) : Boolean
      {
         var _loc4_:ModalDialogContainer = null;
         var _loc2_:Boolean = false;
         var _loc3_:int = param1.length - 1;
         while(_loc3_ >= 0)
         {
            _loc4_ = param1[_loc3_];
            _loc4_.moveBack();
            if(_loc4_.autoChangeLayer)
            {
               _loc4_.updateCopyStageSprite();
               _loc2_ = true;
               return true;
            }
            _loc3_--;
         }
         return false;
      }
      
      private function disableLayers() : void
      {
         var _loc2_:Sprite = null;
         var _loc1_:Array = this.getLayers();
         for each(_loc2_ in _loc1_)
         {
            _loc2_.mouseChildren = false;
            _loc2_.mouseEnabled = false;
         }
      }
      
      private function enableLayers() : void
      {
         var _loc2_:Sprite = null;
         var _loc1_:Array = this.getAllLayers();
         for each(_loc2_ in _loc1_)
         {
            _loc2_.mouseChildren = true;
            _loc2_.mouseEnabled = true;
         }
      }
      
      private function getAllLayers() : Array
      {
         var _loc1_:Array = [];
         _loc1_.push(LayerManager.getBaseScene());
         _loc1_.push(LayerManager.getBaseControl());
         _loc1_.push(LayerManager.getBaseApp());
         _loc1_.push(LayerManager.getBaseIcons());
         _loc1_.push(LayerManager.getFightingScene());
         _loc1_.push(LayerManager.getFightingControl());
         _loc1_.push(LayerManager.getFightingTips());
         return _loc1_;
      }
      
      private function getLayers() : Array
      {
         var _loc1_:Array = [];
         var _loc2_:String = LayerManager.getCurrentLayer();
         if(_loc2_ == LayerManager.BASE_LAYER)
         {
            _loc1_.push(LayerManager.getBaseScene());
            _loc1_.push(LayerManager.getBaseControl());
            _loc1_.push(LayerManager.getBaseApp());
            _loc1_.push(LayerManager.getBaseIcons());
         }
         else if(_loc2_ == LayerManager.FIGHTING_LAYER)
         {
            _loc1_.push(LayerManager.getFightingScene());
            _loc1_.push(LayerManager.getFightingControl());
            _loc1_.push(LayerManager.getFightingTips());
         }
         return _loc1_;
      }
      
      public function get mcArrayMap() : HashMap
      {
         return this._mcArrayMap;
      }
      
      private function deactivateOtherWindow(param1:String) : void
      {
         var _loc4_:ModalDialogContainer = null;
         var _loc2_:Array = this._mcArrayMap.getValue(param1);
         if(_loc2_ == null)
         {
            return;
         }
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_.length)
         {
            _loc4_ = _loc2_[_loc3_];
            _loc4_.deactivate();
            _loc3_++;
         }
      }
      
      private function activateOtherWindow(param1:Array) : void
      {
         if(param1.length < 1)
         {
            return;
         }
         var _loc2_:ModalDialogContainer = param1[param1.length - 1];
         _loc2_.activate();
      }
      
      public function bringToFront(param1:*) : Boolean
      {
         if(param1 is GObject)
         {
            param1 = GObject(param1).displayObject;
         }
         var _loc2_:ModalDialogContainer = this.getModalDialogContainer(param1);
         if(_loc2_ == null)
         {
            return false;
         }
         var _loc3_:String = _loc2_.layerName;
         var _loc4_:Array = this._mcArrayMap.getValue(_loc3_);
         if(_loc4_[_loc4_.length - 1] === _loc2_)
         {
            return true;
         }
         var _loc5_:int = _loc4_.indexOf(_loc2_);
         _loc4_.splice(_loc5_,1);
         _loc4_.push(_loc2_);
         var _loc6_:Array = [LayerManager.getBaseTop(),LayerManager.getFightingTop(),LayerManager.getMovieLayer()];
         var _loc7_:Sprite = _loc6_[this.layerArray.indexOf(_loc3_)];
         _loc7_.setChildIndex(_loc2_,_loc7_.numChildren - 1);
         this.deactivateOtherWindow(_loc3_);
         _loc2_.activate();
         this.nextModalDialogAddBackground(true,_loc4_,_loc4_[_loc4_.length - 2]);
         return true;
      }
      
      private function dispose() : void
      {
         this._mcArrayMap.clear();
         ModalDialogBackground.getInstance().dispose();
      }
   }
}

