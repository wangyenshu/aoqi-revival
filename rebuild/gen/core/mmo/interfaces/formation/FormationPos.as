// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.formation
{
   public class FormationPos
   {
      
      public static const ENABLE_POS:FormationPos = new FormationPos(0);
      
      public static const DISABLE_POS:FormationPos = new FormationPos(-1);
      
      private var _pos:int;
      
      public function FormationPos(param1:int)
      {
         super();
         this._pos = param1;
      }
      
      public function get pos() : int
      {
         return this._pos;
      }
      
      public function match(param1:int) : Boolean
      {
         return this._pos == param1;
      }
   }
}

