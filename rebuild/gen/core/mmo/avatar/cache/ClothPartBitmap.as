// LATER: decompiled from the live material_avatarservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.avatar.cache
{
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.geom.Rectangle;
   import flash.system.ApplicationDomain;
   import flash.utils.getQualifiedClassName;
   import flash.utils.getTimer;
   import mmo.avatar.AvatarService;
   import mmo.common.callback.CallbackInfo;
   import mmo.common.event.EnterFrameManager;
   import mmo.interfaces.avatar.SkinInfo;
   import mmo.interfaces.material.clothes.Clothes;
   import mmo.interfaces.material.clothes.ClothesParts;
   import mmo.loader.LoaderContainer;
   import mmo.play.scene.SceneManager;
   
   public class ClothPartBitmap
   {
      
      private static const CONFIG_TYPE:String = "_CINFO";
      
      private var _cloth:Clothes;
      
      private var _part:ClothesParts;
      
      private var _frameDataList:Vector.<Vector.<FrameData>> = new Vector.<Vector.<FrameData>>();
      
      private var _domain:ApplicationDomain;
      
      private var _repeatBitmapMap:Object = null;
      
      private var _bitmapList:Vector.<BitmapViewInfo> = new Vector.<BitmapViewInfo>();
      
      private var _callbackInfo:CallbackInfo;
      
      private var _skinMC:Sprite;
      
      private var _cachedIndex:int = 0;
      
      private var _cacheMemory:int = -1;
      
      private var _lastFrameEndTime:int;
      
      public function ClothPartBitmap(param1:Clothes, param2:ClothesParts, param3:ApplicationDomain)
      {
         super();
         this._cloth = param1;
         this._part = param2;
         this._domain = param3;
         if(this.skinInfo == null)
         {
            this._domain = null;
         }
      }
      
      public function get skinInfo() : SkinInfo
      {
         var _loc4_:Class = null;
         if(this._domain == null)
         {
            return null;
         }
         var _loc1_:String = this.partNo + CONFIG_TYPE;
         var _loc2_:String = "skin." + this.partNo.substring(0,this.partNo.length - 1) + "." + _loc1_;
         var _loc3_:SkinInfo = null;
         if(this._domain.hasDefinition(_loc1_))
         {
            _loc4_ = this._domain.getDefinition(_loc1_) as Class;
            _loc3_ = new _loc4_();
         }
         else if(this._domain.hasDefinition(_loc2_))
         {
            _loc4_ = this._domain.getDefinition(_loc2_) as Class;
            _loc3_ = new _loc4_();
         }
         return _loc3_;
      }
      
      public function get partNo() : String
      {
         return this._part.clothesNo;
      }
      
      public function get clothPart() : ClothesParts
      {
         return this._part;
      }
      
      public function get frameDataList() : Vector.<Vector.<FrameData>>
      {
         return this._frameDataList;
      }
      
      public function getColCount(param1:int) : int
      {
         if(param1 >= this._frameDataList.length)
         {
            return 0;
         }
         var _loc2_:Vector.<FrameData> = this._frameDataList[param1];
         if(_loc2_ == null)
         {
            return 0;
         }
         return _loc2_.length;
      }
      
      public function cache(param1:Sprite, param2:CallbackInfo) : void
      {
         this._callbackInfo = param2;
         this._repeatBitmapMap = {};
         this._skinMC = param1;
         this.parseBitmapList();
      }
      
      private function onParsed() : void
      {
         this._lastFrameEndTime = getTimer();
         EnterFrameManager.instance.registerLowFrame(this.cacheFrameData,null);
      }
      
      private function parseBitmapList() : void
      {
         var _loc1_:Array = [];
         var _loc2_:DisplayObject = null;
         var _loc3_:int = 0;
         while(_loc3_ < this._skinMC.numChildren)
         {
            _loc2_ = this._skinMC.getChildAt(_loc3_);
            _loc2_.y = Math.round(_loc2_.y);
            _loc2_.x = Math.round(_loc2_.x);
            _loc1_.push(_loc2_);
            _loc3_++;
         }
         _loc1_.sortOn(["y","x"],[Array.NUMERIC,Array.NUMERIC]);
         var _loc4_:int = int.MIN_VALUE;
         var _loc5_:Vector.<FrameData> = null;
         var _loc6_:Bitmap = null;
         var _loc7_:int = -1;
         var _loc8_:int = -1;
         for each(_loc2_ in _loc1_)
         {
            if(_loc2_.y != _loc4_)
            {
               _loc7_++;
               _loc8_ = -1;
               _loc5_ = new Vector.<FrameData>();
               this._frameDataList.push(_loc5_);
               _loc4_ = _loc2_.y;
            }
            _loc8_++;
            _loc6_ = this.getBitmap(_loc2_ as Sprite);
            this._bitmapList.push(new BitmapViewInfo(_loc7_,_loc8_,_loc6_));
            _loc5_.push(null);
         }
         this._skinMC = null;
         this.onParsed();
      }
      
      private function cacheFrameData() : void
      {
         if(SceneManager.getInstance().isSuspend)
         {
            this._lastFrameEndTime = getTimer();
            return;
         }
         var _loc1_:BitmapViewInfo = null;
         var _loc2_:Bitmap = null;
         var _loc3_:FrameData = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         while(true)
         {
            _loc4_ = getTimer() - this._lastFrameEndTime;
            if(_loc4_ >= AvatarService.frameViewCount)
            {
               break;
            }
            _loc5_ = int(LoaderContainer.getFrameTime());
            if(_loc5_ >= AvatarService.frameViewCount)
            {
               break;
            }
            _loc1_ = this._bitmapList[this._cachedIndex];
            _loc3_ = this.getFrameData(_loc1_.bitmap);
            this._frameDataList[_loc1_.row][_loc1_.col] = _loc3_;
            ++this._cachedIndex;
            if(this._cachedIndex == this._bitmapList.length)
            {
               EnterFrameManager.instance.removeLowFrame(this.cacheFrameData);
               this.onAllCached();
               _loc4_ = getTimer() - this._lastFrameEndTime;
               return;
            }
         }
         this._lastFrameEndTime = getTimer();
      }
      
      private function onAllCached() : void
      {
         var _loc1_:BitmapViewInfo = null;
         for each(_loc1_ in this._bitmapList)
         {
            _loc1_.dispose();
         }
         this._bitmapList = null;
         this._repeatBitmapMap = null;
         this._callbackInfo.apply([this]);
         this._callbackInfo.dispose();
         this._callbackInfo = null;
      }
      
      private function getBitmap(param1:Sprite) : Bitmap
      {
         if(param1 == null)
         {
            throw new Error("Error: \n\tclothes part:" + this.partNo + " view container is not sprite");
         }
         if(param1 != null && param1.numChildren == 1)
         {
            return param1.getChildAt(0) as Bitmap;
         }
         return null;
      }
      
      private function getFrameData(param1:Bitmap) : FrameData
      {
         if(param1 == null)
         {
            return null;
         }
         var _loc2_:BitmapData = param1.bitmapData;
         if(_loc2_ == null)
         {
            return null;
         }
         if(_loc2_.width == 4 && _loc2_.height == 4)
         {
            return new FrameData(null,null);
         }
         var _loc3_:Rectangle = new Rectangle(param1.x,param1.y,param1.width,param1.height);
         var _loc4_:String = getQualifiedClassName(_loc2_);
         var _loc5_:ByteBitmapData = this._repeatBitmapMap[_loc4_];
         if(_loc5_ != null)
         {
            return new FrameData(_loc5_,_loc3_);
         }
         var _loc6_:ByteBitmapData = new ByteBitmapData(_loc2_);
         var _loc7_:FrameData = new FrameData(_loc6_,_loc3_);
         if(_loc4_ != "flash.display::BitmapData")
         {
            this._repeatBitmapMap[_loc4_] = _loc6_;
         }
         return _loc7_;
      }
      
      public function getFrameCache(param1:int, param2:int) : FrameData
      {
         if(this._frameDataList == null || param1 >= this._frameDataList.length)
         {
            return null;
         }
         var _loc3_:Vector.<FrameData> = this._frameDataList[param1];
         if(_loc3_ == null || param2 >= _loc3_.length)
         {
            return null;
         }
         return _loc3_[param2];
      }
      
      public function getCacheMemory() : Number
      {
         var _loc2_:Vector.<FrameData> = null;
         var _loc3_:FrameData = null;
         if(this._cacheMemory != -1)
         {
            return this._cacheMemory;
         }
         var _loc1_:Number = 0;
         for each(_loc2_ in this._frameDataList)
         {
            for each(_loc3_ in _loc2_)
            {
               if(_loc3_ != null)
               {
                  _loc1_ += _loc3_.getCacheMemory();
               }
            }
         }
         this._cacheMemory = _loc1_;
         return this._cacheMemory;
      }
      
      public function dispose() : void
      {
         this._domain = null;
         this._part = null;
         this._cloth = null;
         this.disposeFrameDataList();
      }
      
      private function disposeFrameDataList() : void
      {
         var _loc1_:Vector.<FrameData> = null;
         var _loc2_:FrameData = null;
         for each(_loc1_ in this._frameDataList)
         {
            if(_loc1_ != null)
            {
               for each(_loc2_ in _loc1_)
               {
                  if(_loc2_ != null)
                  {
                     _loc2_.dispose();
                  }
               }
            }
         }
         this._frameDataList = null;
      }
   }
}

