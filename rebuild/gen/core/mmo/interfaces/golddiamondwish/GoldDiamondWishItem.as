// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.golddiamondwish
{
   import com.adobe.utils.StringUtil;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.material.IMaterialService;
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.clothes.IClothesService;
   
   public class GoldDiamondWishItem
   {
      
      private var _itemKey:String;
      
      private var _wishType:int;
      
      private var _material:Material;
      
      private var _isRealized:Boolean;
      
      private var _hasGetBonus:Boolean;
      
      private var _userName:String;
      
      private var _nickName:String;
      
      private var _clothesStr:String;
      
      private var _addTimeKey:String;
      
      public function GoldDiamondWishItem()
      {
         super();
      }
      
      public function get itemKey() : String
      {
         return this._itemKey;
      }
      
      public function get wishType() : int
      {
         return this._wishType;
      }
      
      public function get isRealized() : Boolean
      {
         return !StringUtil.isNullOrEmpty(this._userName);
      }
      
      public function get hasGetBonus() : Boolean
      {
         return this._hasGetBonus;
      }
      
      public function get userName() : String
      {
         return this._userName;
      }
      
      public function get nickName() : String
      {
         return this._nickName;
      }
      
      public function get clothesStr() : String
      {
         return this._clothesStr;
      }
      
      public function get material() : Material
      {
         return this._material;
      }
      
      public function get addTimeKey() : String
      {
         return this._addTimeKey;
      }
      
      public function setWishItemRealized(param1:String, param2:String) : void
      {
         this._nickName = param1;
         this._userName = param2;
         var _loc3_:IClothesService = ServiceContainer.getService(IClothesService);
         this._clothesStr = _loc3_.getMyAvatarInfo().toString();
         this._isRealized = true;
      }
      
      public function parseFromServer(param1:Object) : void
      {
         this._nickName = param1["nn"];
         this._userName = param1["rn"];
         this._clothesStr = param1["cl"];
         this._itemKey = param1["ms"];
         this._hasGetBonus = param1["ga"];
         this._addTimeKey = param1["wt"];
         this._wishType = param1["ty"];
         var _loc2_:int = int(this._itemKey.split(":")[0]);
         var _loc3_:int = int(this._itemKey.split(":")[1]);
         var _loc4_:IMaterialService = ServiceContainer.getMaterialService(_loc2_);
         this._material = _loc4_.getMaterialById(_loc3_);
      }
   }
}

