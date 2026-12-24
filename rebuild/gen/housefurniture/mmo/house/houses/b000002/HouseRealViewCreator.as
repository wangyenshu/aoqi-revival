// LATER: decompiled from the live house/housefurnitureservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.house.houses.b000002
{
   import mmo.loader.scheduler.ResPriority;
   import mmo.loader.scheduler.ResScheduler;
   import mmo.play.scene.SceneManager;
   
   public class HouseRealViewCreator
   {
      
      private static var _instance:HouseRealViewCreator;
      
      private static const viewClass:String = "mmo.furniture.b#id#_C";
      
      private static const furnitureUrlPrefix:String = "furniture/b";
      
      public function HouseRealViewCreator()
      {
         super();
      }
      
      public static function get instance() : HouseRealViewCreator
      {
         if(_instance == null)
         {
            _instance = new HouseRealViewCreator();
         }
         return _instance;
      }
      
      public function dispose() : void
      {
         _instance = null;
      }
      
      public function getView(param1:int, param2:Function) : void
      {
         var _loc3_:String = viewClass.replace("#id#",this.getFormatedId(param1));
         var _loc4_:Object = this.tryGetObject(_loc3_);
         if(_loc4_ != null)
         {
            param2(_loc4_);
         }
         ResScheduler.getResource(this.getFurnitureUrl(param1),param2,_loc3_,null,null,ResPriority.NORMAL,false,SceneManager.getInstance().loadedSceneInfo.applicationDomain);
      }
      
      private function tryGetObject(param1:String) : Object
      {
         if(!SceneManager.getInstance().loadedSceneInfo.applicationDomain.hasDefinition(param1))
         {
            return null;
         }
         var _loc2_:Class = SceneManager.getInstance().loadedSceneInfo.applicationDomain.getDefinition(param1) as Class;
         return new _loc2_();
      }
      
      private function getFurnitureUrl(param1:int) : String
      {
         return furnitureUrlPrefix + this.getFormatedId(param1);
      }
      
      private function getFormatedId(param1:int) : String
      {
         var _loc2_:String = "000000";
         var _loc3_:String = param1.toString();
         return _loc2_.substr(0,_loc2_.length - _loc3_.length) + _loc3_;
      }
   }
}

