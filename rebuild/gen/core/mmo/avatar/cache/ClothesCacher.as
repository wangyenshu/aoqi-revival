// LATER: decompiled from the live material_avatarservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.avatar.cache
{
   import flash.events.TimerEvent;
   import flash.utils.Timer;
   import mmo.framework.comm.SocketClient;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.material.clothes.Clothes;
   import mmo.interfaces.material.clothes.IClothesService;
   import mmo.interfaces.material.clothes.UserClothes;
   import mmo.loader.common.datastructures.HashMap;
   import mmo.play.scene.SceneManager;
   import mmo.play.scene.SceneManagerEvent;
   import mmo.socketserver.data.User;
   
   public class ClothesCacher
   {
      
      public static const instance:ClothesCacher = new ClothesCacher();
      
      private static const GC_MAX_CACHE_COUNT:int = 0;
      
      private static const MAX_USE_TOP_COUNT:int = 0;
      
      private static const STATIC_FIX_CLOTHES:Array = [1];
      
      private var _clothesLoader:ClothesLoader;
      
      private var _cacheCount:int = 0;
      
      private var _cachedClothesMap:Object = {};
      
      private var _clothesUseInfoMap:HashMap = new HashMap();
      
      private var _callbackList:Array = [];
      
      private var _clothesService:IClothesService;
      
      private var _cacheMemory:int = 0;
      
      private var _gcTimer:Timer = new Timer(1000 * 60 * 5);
      
      public function ClothesCacher()
      {
         super();
         this._clothesLoader = new ClothesLoader();
         this._clothesLoader.addEventListener(ClothesLoaderEvent.onLoadedCloth,this.onLoadedCloth);
         this._clothesService = ServiceContainer.getService(IClothesService) as IClothesService;
         SceneManager.getInstance().addEventListener(SceneManagerEvent.DISPOSED_SCENE,this.onSceneDisposed);
         this._gcTimer.addEventListener(TimerEvent.TIMER,this.onGcTimer);
         this._gcTimer.start();
      }
      
      public function hasCache(param1:int) : Boolean
      {
         return this._cachedClothesMap.hasOwnProperty(param1);
      }
      
      public function getClothCache(param1:int) : ClothBitmap
      {
         var _loc2_:ClothBitmap = this._cachedClothesMap[param1];
         if(_loc2_ == null)
         {
            throw new Error("can not find cloth cache:" + param1);
         }
         return _loc2_;
      }
      
      public function releaseClothes(param1:Array) : void
      {
         var _loc4_:ClothBitmap = null;
         var _loc5_:ClothUseInfo = null;
         var _loc6_:Clothes = null;
         var _loc2_:Array = this.getFix_Clothes();
         var _loc3_:Number = new Date().getTime();
         for each(_loc6_ in param1)
         {
            _loc5_ = this.getClothUseInfo(_loc6_.clothesId);
            _loc5_.unUse();
            if(_loc2_.indexOf(_loc6_.clothesId) == -1)
            {
               if(!SceneManager.getInstance().isSuspend)
               {
                  if(!_loc5_.haveUsed)
                  {
                     _loc4_ = this._cachedClothesMap[_loc6_.clothesId];
                     if(_loc4_ != null)
                     {
                        this.removeCache(_loc4_);
                     }
                  }
               }
            }
         }
      }
      
      public function cacheUserClothes(param1:Array, param2:Function, param3:*, param4:Object) : void
      {
         var _loc6_:UserClothes = null;
         var _loc5_:Array = [];
         for each(_loc6_ in param1)
         {
            _loc5_.push(_loc6_.material);
         }
         this.cacheClothes(_loc5_,param2,param3,param4);
      }
      
      public function cacheClothes(param1:Array, param2:Function, param3:*, param4:Object) : void
      {
         var _loc5_:Clothes = null;
         var _loc7_:ClothBitmap = null;
         var _loc8_:int = 0;
         var _loc6_:ClothCacheCallbackInfo = new ClothCacheCallbackInfo(param2,param3,param1,param4);
         this._callbackList.push(_loc6_);
         for each(_loc5_ in param1)
         {
            this.getClothUseInfo(_loc5_.clothesId).addUseTime();
            if(this.hasCache(_loc5_.clothesId))
            {
               _loc7_ = this.getClothCache(_loc5_.clothesId);
               _loc6_.onLoadedCloth(_loc7_.cloth);
            }
            else
            {
               this._clothesLoader.pushCloth(_loc5_);
            }
         }
         if(_loc6_.isCompleted)
         {
            _loc6_.dispose();
            _loc8_ = this._callbackList.indexOf(_loc6_);
            if(_loc8_ != -1)
            {
               this._callbackList.splice(_loc8_,1);
            }
         }
      }
      
      private function onLoadedCloth(param1:ClothesLoaderEvent) : void
      {
         var _loc4_:ClothCacheCallbackInfo = null;
         var _loc2_:ClothBitmap = param1.clothBitmap;
         this.cacheCloth(_loc2_);
         var _loc3_:* = int(this._callbackList.length - 1);
         while(_loc3_ >= 0)
         {
            _loc4_ = this._callbackList[_loc3_];
            _loc4_.onLoadedCloth(_loc2_.cloth);
            if(_loc4_.isCompleted)
            {
               this._callbackList.splice(_loc3_,1);
            }
            _loc3_--;
         }
      }
      
      private function cacheCloth(param1:ClothBitmap) : void
      {
         var _loc2_:int = param1.clothId;
         if(this.hasCache(_loc2_))
         {
            return;
         }
         this._cachedClothesMap[_loc2_] = param1;
         ++this._cacheCount;
         var _loc3_:int = int(param1.getCacheMemory() / 1024 * 100) / 100;
         this._cacheMemory += _loc3_;
      }
      
      private function onSceneDisposed(param1:SceneManagerEvent) : void
      {
         var _loc2_:ClothCacheCallbackInfo = null;
         this.gcCache();
         for each(_loc2_ in this._callbackList)
         {
            _loc2_.dispose();
         }
         this._callbackList = [];
      }
      
      private function getClothUseInfo(param1:int) : ClothUseInfo
      {
         var _loc2_:ClothUseInfo = this._clothesUseInfoMap.getValue(param1);
         if(_loc2_ == null)
         {
            _loc2_ = new ClothUseInfo(param1);
            this._clothesUseInfoMap.add(param1,_loc2_);
         }
         return _loc2_;
      }
      
      private function gcCache() : void
      {
         var _loc3_:ClothBitmap = null;
         this._clothesLoader.reset();
         var _loc1_:Array = [];
         var _loc2_:Array = this.getFix_Clothes();
         for each(_loc3_ in this._cachedClothesMap)
         {
            if(_loc2_.indexOf(_loc3_.clothId) == -1)
            {
               _loc1_.push(_loc3_);
            }
         }
         this.removeClothBitmapList(_loc1_);
         this._cacheMemory = 0;
      }
      
      private function onGcTimer(param1:TimerEvent) : void
      {
         if(SceneManager.getInstance().isSuspend)
         {
            return;
         }
         this.gcUnUseCache();
      }
      
      private function gcUnUseCache() : void
      {
         var _loc4_:ClothBitmap = null;
         var _loc1_:Array = [];
         var _loc2_:Number = new Date().getTime();
         var _loc3_:Array = this.getFix_Clothes();
         for each(_loc4_ in this._cachedClothesMap)
         {
            if(_loc3_.indexOf(_loc4_.clothId) == -1)
            {
               if(!this.getClothUseInfo(_loc4_.clothId).haveUsed)
               {
                  _loc1_.push(_loc4_);
               }
            }
         }
         this.removeClothBitmapList(_loc1_);
      }
      
      private function getFix_Clothes() : Array
      {
         var _loc1_:Array = this.getMyAvatarClothes();
         var _loc2_:Array = this.getUseTopClothes();
         return _loc1_.concat(_loc2_).concat(STATIC_FIX_CLOTHES);
      }
      
      private function removeClothBitmapList(param1:Array) : *
      {
         var _loc3_:ClothBitmap = null;
         var _loc2_:int = 0;
         while(_loc2_ < param1.length)
         {
            _loc3_ = param1[_loc2_];
            this.removeCache(_loc3_);
            _loc2_++;
         }
      }
      
      private function removeCache(param1:ClothBitmap) : void
      {
         delete this._cachedClothesMap[param1.clothId];
         param1.dispose();
         --this._cacheCount;
      }
      
      private function getMyAvatarClothes() : Array
      {
         var _loc6_:String = null;
         var _loc1_:Array = this._clothesService.getMyAvatarInfo().getClothes();
         if(SocketClient.instance.activeRoom == null)
         {
            return [];
         }
         var _loc2_:User = SocketClient.instance.currentUser;
         var _loc3_:String = _loc2_.getVariable("avatar");
         var _loc4_:Array = _loc3_.split(";");
         var _loc5_:Array = [];
         for each(_loc6_ in _loc4_)
         {
            _loc5_.push(int(_loc6_));
         }
         return _loc5_;
      }
      
      private function getUseTopClothes() : Array
      {
         var _loc4_:ClothUseInfo = null;
         if(MAX_USE_TOP_COUNT == 0)
         {
            return [];
         }
         var _loc1_:Array = this._clothesUseInfoMap.getValues();
         _loc1_.sortOn("totalTimes",Array.NUMERIC | Array.DESCENDING);
         var _loc2_:Array = [];
         var _loc3_:int = 0;
         for each(_loc4_ in _loc1_)
         {
            if(!(_loc4_ == null || _loc4_.clothId >= 20000))
            {
               _loc2_.push(_loc4_.clothId);
               if(++_loc3_ >= MAX_USE_TOP_COUNT)
               {
                  break;
               }
            }
         }
         return _loc2_;
      }
   }
}

