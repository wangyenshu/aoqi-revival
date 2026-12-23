// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material
{
   import flash.events.EventDispatcher;
   import flash.system.ApplicationDomain;
   import mmo.loader.common.datastructures.HashMap;
   import mmo.loader.domain.ApplicationDomainGetter;
   import mmo.play.scene.SceneManager;
   import mmo.play.scene.SceneManagerEvent;
   
   public class MaterialViewCacher extends EventDispatcher
   {
      
      public static const instance:MaterialViewCacher = new MaterialViewCacher();
      
      private var cacheMap:HashMap;
      
      public function MaterialViewCacher()
      {
         super();
         this.cacheMap = new HashMap();
         SceneManager.getInstance().addEventListener(SceneManagerEvent.UNLOAD_SCENE,this.onUnloadScene);
      }
      
      public function cacheView(param1:int, param2:ApplicationDomain) : void
      {
         var _loc3_:ApplicationDomain = this.cacheMap.getValue(param1);
         if(_loc3_ == null)
         {
            this.cacheMap.add(param1,param2);
         }
      }
      
      public function getCache(param1:int) : ApplicationDomain
      {
         var _loc2_:ApplicationDomain = this.cacheMap.getValue(param1);
         if(_loc2_ == null)
         {
            _loc2_ = ApplicationDomainGetter.getTempDomain();
            this.cacheView(param1,_loc2_);
         }
         return _loc2_;
      }
      
      private function onUnloadScene(param1:SceneManagerEvent) : void
      {
         this.cacheMap.clear();
      }
   }
}

