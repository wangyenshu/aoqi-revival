// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.ride.cache
{
   import flash.display.BitmapData;
   import flash.system.ApplicationDomain;
   import mmo.common.event.EnterFrameManager;
   import mmo.interfaces.IDispose;
   import mmo.interfaces.callback.FunCallInfo;
   import mmo.play.ride.cache.layer.RidePetLayerFactory;
   import mmo.play.ride.cache.layer.RidePetLayerInfo;
   
   public class RidePetActionInfo implements IDispose
   {
      
      private static const ActionSpriteSheetClassNamePattern:String = "mmo.ridepet#VER#.pet#Id#.#ActionName#";
      
      private var _petId:int;
      
      private var _actionName:String;
      
      private var _actionXml:XML;
      
      private var _domain:ApplicationDomain;
      
      private var _processedCallback:FunCallInfo;
      
      private var _totalFrames:int;
      
      private var _spriteSheet:BitmapData;
      
      private var _layerList:Vector.<RidePetLayerInfo> = new Vector.<RidePetLayerInfo>();
      
      private var _processedLayerCount:int = 0;
      
      public function RidePetActionInfo(param1:int, param2:String, param3:XML, param4:ApplicationDomain)
      {
         super();
         this._petId = param1;
         this._actionName = param2;
         this._actionXml = param3;
         this._domain = param4;
      }
      
      public function get petId() : int
      {
         return this._petId;
      }
      
      public function get actionName() : String
      {
         return this._actionName;
      }
      
      public function get totalFrames() : int
      {
         return this._totalFrames;
      }
      
      public function get layerList() : Vector.<RidePetLayerInfo>
      {
         return this._layerList;
      }
      
      public function process(param1:FunCallInfo) : void
      {
         var _loc3_:XML = null;
         var _loc4_:RidePetLayerInfo = null;
         this._processedCallback = param1;
         this._totalFrames = this._actionXml.@totalFrames;
         this._spriteSheet = this.getSpriteSheet();
         var _loc2_:XMLList = this._actionXml.Layers.Layer;
         for each(_loc3_ in _loc2_)
         {
            _loc4_ = RidePetLayerFactory.getLayer(_loc3_);
            this._layerList.push(_loc4_);
         }
         EnterFrameManager.instance.registerNextFrame(this.processNextLayer);
      }
      
      private function processNextLayer() : void
      {
         var _loc1_:RidePetLayerInfo = this._layerList[this._processedLayerCount];
         _loc1_.process(this._spriteSheet,new FunCallInfo(this.onLayerProcessed));
      }
      
      private function onLayerProcessed() : void
      {
         ++this._processedLayerCount;
         if(this._processedLayerCount == this._layerList.length)
         {
            this.onProcessed();
            return;
         }
         EnterFrameManager.instance.registerNextFrame(this.processNextLayer);
      }
      
      private function getSpriteSheet() : BitmapData
      {
         var _loc1_:String = ActionSpriteSheetClassNamePattern.replace("#VER#",RidePetResource.VER).replace("#Id#",this._petId);
         _loc1_ = _loc1_.replace("#ActionName#",this._actionName);
         var _loc2_:Class = this._domain.getDefinition(_loc1_) as Class;
         var _loc3_:BitmapData = new _loc2_(0,0);
         var _loc4_:BitmapData = _loc3_.clone();
         _loc3_.dispose();
         return _loc4_;
      }
      
      private function onProcessed() : void
      {
         this._processedCallback.apply();
         this._processedCallback = null;
         this._domain = null;
      }
      
      public function dispose() : void
      {
         var _loc1_:RidePetLayerInfo = null;
         this._actionXml = null;
         this._domain = null;
         this._processedCallback = null;
         this._spriteSheet.dispose();
         this._spriteSheet = null;
         for each(_loc1_ in this._layerList)
         {
            _loc1_.dispose();
         }
         this._layerList = null;
      }
   }
}

