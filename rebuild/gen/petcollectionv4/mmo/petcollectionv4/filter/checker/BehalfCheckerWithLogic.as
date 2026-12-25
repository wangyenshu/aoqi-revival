// LATER: decompiled from the live petcollectionv4/petcollection.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.petcollectionv4.filter.checker
{
   public class BehalfCheckerWithLogic extends BehalfChecker
   {
      
      private static const STATE_BLANK:int = 0;
      
      private static const STATE_OR:int = 1;
      
      private static const STATE_AND:int = 2;
      
      private var _state:int;
      
      public function BehalfCheckerWithLogic(param1:int = 0)
      {
         super();
         this._state = param1;
      }
      
      override public function isSelected() : Boolean
      {
         return this._state != STATE_BLANK;
      }
      
      override public function get selectedIndex() : int
      {
         return this._state;
      }
      
      override public function setSelected(param1:Boolean) : void
      {
         if(param1)
         {
            this._state = STATE_OR;
         }
         else
         {
            this._state = STATE_BLANK;
         }
      }
      
      override public function clickNext() : void
      {
         this._state = (this._state + 1) % (STATE_AND + 1);
      }
      
      override public function isLogicOr() : Boolean
      {
         return this._state == STATE_OR;
      }
   }
}

