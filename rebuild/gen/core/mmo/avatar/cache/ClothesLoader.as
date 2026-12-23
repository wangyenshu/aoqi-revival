// LATER: decompiled from the live material_avatarservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.avatar.cache
{
   import flash.events.EventDispatcher;
   import flash.system.ApplicationDomain;
   import mmo.avatar.AvatarService;
   import mmo.common.event.EnterFrameManager;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.material.clothes.Clothes;
   import mmo.interfaces.material.clothes.IClothesService;
   import mmo.loader.domain.ApplicationDomainGetter;
   import mmo.loader.scheduler.ResPriority;
   import mmo.loader.scheduler.ResScheduler;
   import mmo.play.scene.SceneManager;
   
   public class ClothesLoader extends EventDispatcher
   {
      
      private static const FILE_PATH:String = "skin/";
      
      private static const MAX_LOAD_COUNT:int = 2;
      
      private var _loadingClothes:Array = [];
      
      private var _watingClohtes:Array = [];
      
      private var _allClothes:Array = [];
      
      private var _version:int = 0;
      
      private var _watingCacheClothes:Array = [];
      
      private var _chachingCloth:LoadedCloth;
      
      public function ClothesLoader()
      {
         var _loc2_:int = 0;
         var _loc3_:Clothes = null;
         super();
         var _loc1_:IClothesService = ServiceContainer.getService(IClothesService);
         for each(_loc2_ in AvatarService.defaultClothIds)
         {
            _loc3_ = _loc1_.getClothesDataById(_loc2_);
            this.onLoadedCloth(_loc3_,ApplicationDomain.currentDomain);
         }
         this.reset();
         EnterFrameManager.instance.registerFun(this.onEnterFrame,null,1);
      }
      
      public function reset() : void
      {
         var _loc1_:Clothes = null;
         this._allClothes = [];
         for each(_loc1_ in this._loadingClothes)
         {
            ResScheduler.cancelURL(this.getClothFile(_loc1_));
         }
         this._loadingClothes = [];
         this._watingClohtes = [];
         ++this._version;
      }
      
      public function haveCloth(param1:Clothes) : Boolean
      {
         if(this._allClothes.indexOf(param1.clothesId) != -1)
         {
            return true;
         }
         return false;
      }
      
      public function pushCloth(param1:Clothes) : Boolean
      {
         if(this.haveCloth(param1))
         {
            return false;
         }
         if(param1.clothesId > 10000 && this.isMyAvatarInfoClothes(param1.clothesId))
         {
            this._watingClohtes.unshift(param1);
            this._allClothes.unshift(param1.clothesId);
         }
         else
         {
            this._watingClohtes.push(param1);
            this._allClothes.push(param1.clothesId);
         }
         return true;
      }
      
      private function isMyAvatarInfoClothes(param1:int) : Boolean
      {
         var _loc2_:IClothesService = ServiceContainer.getService(IClothesService);
         var _loc3_:String = _loc2_.getMyAvatarInfo().toString();
         _loc3_ = ";" + _loc3_ + ";";
         return _loc3_.indexOf(";" + param1 + ";") != -1;
      }
      
      private function onEnterFrame() : void
      {
         if(SceneManager.getInstance().isSuspend)
         {
            return;
         }
         this.tryLoadCloth();
         this.tryCacheCloth();
      }
      
      private function tryLoadCloth() : void
      {
         if(this._loadingClothes.length >= MAX_LOAD_COUNT)
         {
            return;
         }
         if(this._watingClohtes.length == 0)
         {
            return;
         }
         this.loadCloth();
      }
      
      private function loadCloth() : void
      {
         var fileName:String;
         var resPrority:int;
         var cloth:Clothes = null;
         var thisObject:ClothesLoader = null;
         var version:int = 0;
         var loadDomain:ApplicationDomain = null;
         var clothBitmap:ClothBitmap = null;
         cloth = this._watingClohtes.shift();
         this._loadingClothes.push(cloth);
         if(ClothesCacher.instance.hasCache(cloth.clothesId))
         {
            clothBitmap = ClothesCacher.instance.getClothCache(cloth.clothesId);
            this.onClothCached(clothBitmap);
            return;
         }
         thisObject = this;
         version = this._version;
         loadDomain = ApplicationDomainGetter.getTempDomain();
         fileName = this.getClothFile(cloth);
         resPrority = this.isMyAvatarInfoClothes(cloth.clothesId) ? int(ResPriority.LOW) : int(ResPriority.LOWEST);
         ResScheduler.getResource(fileName,function(param1:Object):*
         {
            if(version != thisObject._version)
            {
               return;
            }
            thisObject.onLoadedCloth(cloth,loadDomain);
         },"",null,null,resPrority,true,loadDomain);
      }
      
      private function onLoadedCloth(param1:Clothes, param2:ApplicationDomain) : void
      {
         this._watingCacheClothes.push(new LoadedCloth(param1,param2));
      }
      
      private function tryCacheCloth() : void
      {
         if(this._chachingCloth != null)
         {
            return;
         }
         if(this._watingCacheClothes.length == 0)
         {
            return;
         }
         this._chachingCloth = this._watingCacheClothes.shift();
         this._chachingCloth.cache(this.onClothCached,this);
      }
      
      private function onClothCached(param1:ClothBitmap) : *
      {
         var _loc2_:Clothes = param1.cloth;
         var _loc3_:int = this._loadingClothes.indexOf(_loc2_);
         this._loadingClothes.splice(_loc3_,1);
         _loc3_ = this._allClothes.indexOf(_loc2_.clothesId);
         this._allClothes.splice(_loc3_,1);
         this.dispatchEvent(new ClothesLoaderEvent(ClothesLoaderEvent.onLoadedCloth,param1));
         this._chachingCloth = null;
         this.tryCacheCloth();
      }
      
      private function getClothFile(param1:Clothes) : String
      {
         return "skin/" + param1.fileName;
      }
   }
}

