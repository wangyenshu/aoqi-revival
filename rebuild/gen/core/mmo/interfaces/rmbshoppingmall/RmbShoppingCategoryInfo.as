// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.rmbshoppingmall
{
   public class RmbShoppingCategoryInfo
   {
      
      private var _categoryType:int;
      
      private var _types:Array;
      
      private var _name:String;
      
      public function RmbShoppingCategoryInfo(param1:int, param2:Array, param3:String)
      {
         super();
         this._categoryType = param1;
         this._types = param2;
         this._name = param3;
      }
      
      public function get name() : String
      {
         return this._name;
      }
      
      public function get types() : Array
      {
         return this._types;
      }
      
      public function get categoryType() : int
      {
         return this._categoryType;
      }
   }
}

