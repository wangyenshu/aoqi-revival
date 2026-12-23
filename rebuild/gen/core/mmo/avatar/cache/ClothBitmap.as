// LATER: decompiled from the live material_avatarservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.avatar.cache
{
   import mmo.interfaces.material.clothes.Clothes;
   
   public class ClothBitmap
   {
      
      private var _cloth:Clothes;
      
      private var _parts:Object = {};
      
      private var _isClone:Boolean = false;
      
      private var _cacheMemory:int = -1;
      
      public function ClothBitmap(param1:Clothes, param2:Array)
      {
         var _loc3_:ClothPartBitmap = null;
         super();
         this._cloth = param1;
         for each(_loc3_ in param2)
         {
            this._parts[_loc3_.partNo] = _loc3_;
         }
      }
      
      public function get cloth() : Clothes
      {
         return this._cloth;
      }
      
      public function get clothId() : int
      {
         return this._cloth.clothesId;
      }
      
      public function getPart(param1:String) : ClothPartBitmap
      {
         return this._parts[param1];
      }
      
      public function get isClone() : Boolean
      {
         return this._isClone;
      }
      
      public function getCacheMemory() : Number
      {
         var _loc2_:ClothPartBitmap = null;
         if(this._cacheMemory != -1)
         {
            return this._cacheMemory;
         }
         var _loc1_:Number = 0;
         for each(_loc2_ in this._parts)
         {
            _loc1_ += _loc2_.getCacheMemory();
         }
         this._cacheMemory = _loc1_;
         return this._cacheMemory;
      }
      
      public function dispose() : void
      {
         var _loc1_:ClothPartBitmap = null;
         for each(_loc1_ in this._parts)
         {
            _loc1_.dispose();
         }
         this._parts = null;
         this._cloth = null;
      }
   }
}

