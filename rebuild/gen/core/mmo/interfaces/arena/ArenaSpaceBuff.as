// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.arena
{
   public class ArenaSpaceBuff
   {
      
      private var _id:int = 0;
      
      private var _name:String = "";
      
      private var _effects:Array = [];
      
      private var _descs:Array = [];
      
      public function ArenaSpaceBuff(param1:int, param2:String, param3:Array)
      {
         super();
         this._id = param1;
         this._name = param2;
         this._descs = param3;
      }
      
      public function get id() : int
      {
         return this._id;
      }
      
      public function get name() : String
      {
         return this._name;
      }
      
      public function get descs() : Array
      {
         return this._descs;
      }
   }
}

