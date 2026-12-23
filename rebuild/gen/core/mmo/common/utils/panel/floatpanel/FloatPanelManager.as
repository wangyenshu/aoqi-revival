// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.panel.floatpanel
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.EventDispatcher;
   import flash.utils.Dictionary;
   import mmo.common.DisplayUtil;
   import mmo.common.utils.effect.fade.FadeInEffect;
   import mmo.common.utils.effect.fade.FadeOutEffect;
   import mmo.common.utils.effect.popup.PopDownEffect;
   import mmo.common.utils.effect.popup.PopUpEffect;
   import mmo.common.utils.panel.PanelEffect;
   import mmo.common.utils.panel.PanelEvent;
   import mmo.common.utils.panel.PanelProxy;
   import mmo.interfaces.IDispose;
   import mmo.loader.LoaderContainer;
   import mmo.loader.layer.LayerManager;
   
   public class FloatPanelManager extends EventDispatcher
   {
      
      private static var _instance:FloatPanelManager;
      
      private var _windowTable:Dictionary;
      
      private var _dragAreaTable:Dictionary;
      
      private var _cannotClearAllTables:Array;
      
      public function FloatPanelManager()
      {
         super();
         if(_instance != null)
         {
            throw new Error("FloatPanelWindow is implemented as Singleton!");
         }
         this._windowTable = new Dictionary();
         this._dragAreaTable = new Dictionary();
         this._cannotClearAllTables = [];
      }
      
      public static function getInstance() : FloatPanelManager
      {
         if(_instance == null)
         {
            _instance = new FloatPanelManager();
         }
         return _instance;
      }
      
      public function addFloatPanel(param1:DisplayObject, param2:int = -1, param3:int = -1, param4:DisplayObject = null, param5:int = 0, param6:Boolean = true) : Boolean
      {
         param5 = PanelEffect.NONE;
         if(!param6)
         {
            this._cannotClearAllTables.push(param1);
         }
         if(this._windowTable[param1] != null && this._windowTable[param1] != undefined)
         {
            this._addFloatPanel(param1,param1.x,param1.y,this._dragAreaTable[param1],PanelEffect.NONE);
            return false;
         }
         this._windowTable[param1] = param1;
         this._dragAreaTable[param1] = param4;
         this._addFloatPanel(param1,param2,param3,param4,param5);
         return true;
      }
      
      private function _addFloatPanel(param1:DisplayObject, param2:int = -1, param3:int = -1, param4:DisplayObject = null, param5:int = 0) : void
      {
         var _loc6_:Sprite = null;
         if(param2 == -1)
         {
            param2 = (LoaderContainer.stageWidth - param1.width) * 0.5;
         }
         param1.x = param2;
         if(param3 == -1)
         {
            param3 = (LoaderContainer.stageHeight - param1.height) * 0.5;
         }
         param1.y = param3;
         var _loc7_:String = LayerManager.getCurrentLayer();
         if(_loc7_ == LayerManager.BASE_LAYER)
         {
            _loc6_ = LayerManager.getBaseTop();
         }
         else
         {
            _loc6_ = LayerManager.getFightingTop();
         }
         if(param5 == PanelEffect.POP)
         {
            this._windowTable[param1] = new PopUpEffect(_loc6_,param1,param1.x + param1.width * 0.45,param1.y + param1.height * 0.45,param1.x,param1.y,0.3,this.onPanelAdded);
         }
         else if(param5 == PanelEffect.FADE)
         {
            this._windowTable[param1] = new FadeInEffect(_loc6_,param1,param1.x,param1.y,0.2,this.onPanelAdded);
         }
         else
         {
            _loc6_.addChild(param1);
            this.onPanelAdded(param1);
         }
      }
      
      public function removeFloatPanel(param1:DisplayObject, param2:int = 2) : Boolean
      {
         param2 = PanelEffect.NONE;
         var _loc3_:int = this._cannotClearAllTables.indexOf(param1);
         if(_loc3_ >= 0)
         {
            this._cannotClearAllTables.splice(_loc3_,1);
         }
         if(this._windowTable[param1] == null)
         {
            return false;
         }
         this._dragAreaTable[param1] = null;
         delete this._dragAreaTable[param1];
         (this._windowTable[param1] as IDispose).dispose();
         if(!(this._windowTable[param1] is PanelProxy))
         {
            this._windowTable[param1] = null;
            delete this._windowTable[param1];
            return true;
         }
         this._windowTable[param1] = null;
         delete this._windowTable[param1];
         if(param2 == PanelEffect.POP)
         {
            new PopDownEffect(param1,param1.x + param1.width * 0.45,param1.y + param1.height * 0.45,0.25,this.onPanelRemoved);
         }
         else if(param2 == PanelEffect.FADE)
         {
            new FadeOutEffect(param1,0.25,this.onPanelRemoved);
         }
         else
         {
            DisplayUtil.stopAndRemove(param1);
            this.onPanelRemoved(param1);
         }
         return true;
      }
      
      public function clearAll() : void
      {
         var _loc1_:Object = null;
         var _loc2_:DisplayObject = null;
         for each(_loc1_ in this._windowTable)
         {
            _loc2_ = _loc1_ as DisplayObject;
            if(_loc2_ == null)
            {
            }
            if(_loc1_ is PanelProxy)
            {
               _loc2_ = PanelProxy(_loc1_).window;
            }
            if(this._cannotClearAllTables.indexOf(_loc2_) < 0)
            {
               if(_loc1_ is PopUpEffect)
               {
                  _loc2_ = PopUpEffect(_loc1_).window;
               }
               this.removeFloatPanel(_loc2_,PanelEffect.NONE);
               this._windowTable[_loc2_] = null;
               delete this._windowTable[_loc2_];
               this._dragAreaTable[_loc2_] = null;
               delete this._dragAreaTable[_loc2_];
            }
         }
      }
      
      private function onPanelAdded(param1:DisplayObject) : void
      {
         this._windowTable[param1] = new PanelProxy(param1,this._dragAreaTable[param1]);
         (this._windowTable[param1] as PanelProxy).init();
         param1.dispatchEvent(new PanelEvent(PanelEvent.ADDED));
         this.dispatchEvent(new PanelEvent(PanelEvent.WINDOW_ADDED,{"window":param1}));
      }
      
      private function onPanelRemoved(param1:DisplayObject) : void
      {
         param1.dispatchEvent(new PanelEvent(PanelEvent.REMOVED));
         this.dispatchEvent(new PanelEvent(PanelEvent.WINDOW_REMOVE,{"window":param1}));
      }
   }
}

