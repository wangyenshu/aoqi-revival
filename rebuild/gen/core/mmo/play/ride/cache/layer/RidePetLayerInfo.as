// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.ride.cache.layer
{
   import flash.display.BitmapData;
   import mmo.interfaces.IDispose;
   import mmo.interfaces.callback.FunCallInfo;
   import mmo.play.ride.cache.keyframe.RidePetKeyFrameInfo;
   
   public class RidePetLayerInfo implements IDispose
   {
      
      private var _layerIndex:int;
      
      private var _layerType:String;
      
      private var _totalFrames:int;
      
      private var _processedCallback:FunCallInfo;
      
      protected var _layerXml:XML;
      
      protected var _spriteSheet:BitmapData;
      
      protected var _keyFrameMap:Object = {};
      
      protected var _keyFrameList:Vector.<RidePetKeyFrameInfo> = new Vector.<RidePetKeyFrameInfo>();
      
      protected var _isDisposed:Boolean = false;
      
      public function RidePetLayerInfo(param1:int, param2:String, param3:XML)
      {
         super();
         this._layerIndex = param1;
         this._layerType = param2;
         this._layerXml = param3;
         this._totalFrames = new int(this._layerXml.TimeLine.@totalFrames);
      }
      
      public function get layerIndex() : int
      {
         return this._layerIndex;
      }
      
      public function get layerType() : String
      {
         return this._layerType;
      }
      
      public function get totalFrames() : int
      {
         return this._totalFrames;
      }
      
      public function getKeyFrameInfo(param1:int) : RidePetKeyFrameInfo
      {
         return this._keyFrameMap[param1];
      }
      
      public function process(param1:BitmapData, param2:FunCallInfo) : void
      {
         this._spriteSheet = param1;
         this._processedCallback = param2;
         this.processLayer();
      }
      
      protected function processLayer() : void
      {
      }
      
      protected function onProcessed() : void
      {
         this._processedCallback.invoke();
         this._processedCallback = null;
         this._spriteSheet = null;
      }
      
      public function dispose() : void
      {
         var _loc1_:RidePetKeyFrameInfo = null;
         this._isDisposed = true;
         this._spriteSheet = null;
         this._processedCallback = null;
         this._keyFrameMap = null;
         for each(_loc1_ in this._keyFrameList)
         {
            _loc1_.dispose();
         }
         this._keyFrameList = null;
      }
   }
}

