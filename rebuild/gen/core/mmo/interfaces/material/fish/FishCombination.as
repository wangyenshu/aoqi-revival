// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.fish
{
   public class FishCombination
   {
      
      private var _combinationId:int;
      
      private var _combinationName:String;
      
      private var _fishIdList:Array;
      
      private var _utitage:int;
      
      private var _viewId:int;
      
      public function FishCombination(param1:int, param2:String, param3:Array, param4:int, param5:int)
      {
         super();
         this._combinationId = param1;
         this._combinationName = param2;
         this._fishIdList = param3;
         this._utitage = param4;
         this._viewId = param5;
      }
      
      public function get combinationId() : int
      {
         return this._combinationId;
      }
      
      public function get combinationName() : String
      {
         return this._combinationName;
      }
      
      public function get fishIdList() : Array
      {
         return this._fishIdList;
      }
      
      public function get utitage() : int
      {
         return this._utitage;
      }
      
      public function get viewId() : int
      {
         return this._viewId;
      }
   }
}

