// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.reward.pet
{
   public class ActPetPrizeState
   {
      
      private var _stateOpen:Boolean;
      
      private var _stateGain:Boolean;
      
      public function ActPetPrizeState()
      {
         super();
         this._stateOpen = false;
         this._stateGain = false;
      }
      
      public function get isOpen() : Boolean
      {
         return this._stateOpen;
      }
      
      public function get isGain() : Boolean
      {
         return this._stateGain;
      }
      
      public function get justOpen() : Boolean
      {
         return this.isOpen && !this.isGain;
      }
      
      internal function setOpen(param1:Boolean) : void
      {
         this._stateOpen = param1;
      }
      
      internal function setGain(param1:Boolean) : void
      {
         if(param1)
         {
            this.setOpen(param1);
         }
         this._stateGain = param1;
      }
   }
}

