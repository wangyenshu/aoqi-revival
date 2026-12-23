// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material
{
   import flash.utils.getDefinitionByName;
   
   public class MaterialTypeIdData
   {
      
      private var _type:int;
      
      private var _id:int;
      
      public function MaterialTypeIdData(param1:*, param2:int = -1)
      {
         var _loc3_:Array = null;
         super();
         if(param1 is int)
         {
            this._type = param1;
            this._id = param2;
         }
         if(param1 is String)
         {
            _loc3_ = String(param1).split(":");
            this._type = parseInt(_loc3_[0]);
            this._id = parseInt(_loc3_[1]);
         }
      }
      
      public static function parseStrToArray(param1:String) : Array
      {
         if(param1 == "" || param1 == null)
         {
            return [];
         }
         var _loc2_:Array = param1.split("#");
         var _loc3_:Array = [];
         var _loc4_:* = 0;
         while(_loc4_ < _loc2_.length)
         {
            _loc3_.push(new MaterialTypeIdData(_loc2_[_loc4_]));
            _loc4_++;
         }
         return _loc3_;
      }
      
      public function get type() : int
      {
         return this._type;
      }
      
      public function get id() : int
      {
         return this._id;
      }
      
      public function toString() : String
      {
         return this._type + ":" + this._id;
      }
   }
}

