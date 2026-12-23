// LATER: decompiled from the live material_avatarservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.avatar.cache
{
   import mmo.common.callback.CallbackInfo;
   import mmo.interfaces.material.clothes.Clothes;
   
   public class ClothCacheCallbackInfo extends CallbackInfo
   {
      
      private var _loadList:Array = [];
      
      private var _clothes:Array = [];
      
      public function ClothCacheCallbackInfo(param1:Function, param2:*, param3:Array, param4:Object)
      {
         var _loc5_:Clothes = null;
         super(param4,param1,param2);
         for each(_loc5_ in param3)
         {
            if(this._loadList.indexOf(_loc5_.clothesId) == -1)
            {
               this._clothes.push(_loc5_);
               this._loadList.push(_loc5_.clothesId);
            }
         }
      }
      
      public function get isCompleted() : Boolean
      {
         if(this._loadList.length == 0)
         {
            return true;
         }
         return false;
      }
      
      public function onLoadedCloth(param1:Clothes) : void
      {
         var _loc2_:int = this._loadList.indexOf(param1.clothesId);
         if(_loc2_ != -1)
         {
            this._loadList.splice(_loc2_,1);
         }
         if(this.isCompleted)
         {
            this.apply([this._clothes,this.data]);
         }
      }
      
      override public function dispose() : void
      {
         super.dispose();
         this._clothes = null;
         this._loadList = null;
      }
   }
}

