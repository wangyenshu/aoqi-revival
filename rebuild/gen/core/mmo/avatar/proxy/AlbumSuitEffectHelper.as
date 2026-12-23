// LATER: decompiled from the live material_avatarservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.avatar.proxy
{
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.material.clothes.ClothesSuit;
   import mmo.interfaces.material.clothes.IClothesService;
   import mmo.interfaces.material.clothes.UserClothes;
   
   public class AlbumSuitEffectHelper
   {
      
      public function AlbumSuitEffectHelper()
      {
         super();
      }
      
      public static function filterSuitEffect(param1:Array) : Array
      {
         var _loc5_:UserClothes = null;
         var _loc6_:String = null;
         var _loc7_:ClothesSuit = null;
         var _loc8_:Boolean = false;
         var _loc2_:Array = [];
         var _loc3_:IClothesService = ServiceContainer.getService(IClothesService);
         var _loc4_:Array = [];
         for each(_loc5_ in param1)
         {
            _loc4_.push(_loc5_.materialId);
         }
         for(_loc6_ in AlbumSuitEffectConfig.AlbumEffectSuit)
         {
            _loc8_ = true;
            _loc7_ = _loc3_.getSuitDataById(int(_loc6_));
            if(checkHasSuit(_loc4_,_loc7_))
            {
               _loc2_.push(_loc6_);
            }
         }
         return _loc2_;
      }
      
      private static function checkHasSuit(param1:Array, param2:ClothesSuit) : Boolean
      {
         var _loc3_:int = 0;
         if(!param2 || !param2.clothesList)
         {
            return false;
         }
         for each(_loc3_ in param2.clothesList)
         {
            if(param1.indexOf(_loc3_) == -1)
            {
               return false;
            }
         }
         return true;
      }
   }
}

