// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.clothes
{
   import com.adobe.utils.StringUtil;
   
   public class CustomizeSuitInfo
   {
      
      private static const BASE_IDS:Array = [3211,3212,3213,3214,3215,3216];
      
      private var _index:int;
      
      private var _name:String;
      
      private var _curModelType:int;
      
      private var _avatarInfo:String;
      
      public function CustomizeSuitInfo()
      {
         super();
      }
      
      public function parseParams(param1:int, param2:String) : void
      {
         this._index = param1;
         if(param2 == "")
         {
            this._name = "我的套装" + (param1 + 1);
            this._curModelType = ClothesModelType.CLASSICAL_MODEL;
            this._avatarInfo = "5";
            return;
         }
         var _loc3_:Array = param2.split("@");
         this._name = _loc3_[2];
         this._curModelType = _loc3_[0];
         this._avatarInfo = StringUtil.replace(String(_loc3_[1]),",",";");
      }
      
      public function clone() : CustomizeSuitInfo
      {
         var _loc1_:CustomizeSuitInfo = new CustomizeSuitInfo();
         _loc1_.parseParams(this._index,this._curModelType + "@" + this._avatarInfo + "@" + this._name);
         return _loc1_;
      }
      
      public function get index() : int
      {
         return this._index;
      }
      
      public function updateInfo(param1:int, param2:String) : void
      {
         this._curModelType = param1;
         this._avatarInfo = param2.indexOf(",") > -1 ? StringUtil.replace(param2,",",";") : param2;
      }
      
      public function get avatarInfo() : String
      {
         return this._avatarInfo;
      }
      
      public function get modelType() : int
      {
         return this._curModelType;
      }
      
      public function updateName(param1:String) : void
      {
         this._name = param1;
      }
      
      public function get name() : String
      {
         return this._name;
      }
      
      public function get clothesIds() : Array
      {
         return StringUtil.split2IntegerArray(this._avatarInfo,";");
      }
   }
}

