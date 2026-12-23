// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.zoo.data
{
   public class ZooItemData
   {
      
      private var _itemId:int;
      
      private var _num:int;
      
      public function ZooItemData(param1:int, param2:int)
      {
         super();
         this._itemId = param1;
         this._num = param2;
      }
      
      public function get itemId() : int
      {
         return this._itemId;
      }
      
      public function set num(param1:int) : void
      {
         this._num = param1;
      }
      
      public function get num() : int
      {
         return this._num;
      }
   }
}

