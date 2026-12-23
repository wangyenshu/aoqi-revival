// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.reward.fragment.piece
{
   public class ActRewardInfoPiece
   {
      
      private var _value:String;
      
      public function ActRewardInfoPiece()
      {
         super();
         this._value = "";
      }
      
      public function set value(param1:*) : void
      {
         this._value = param1.toString();
      }
      
      public function selfChange(param1:*) : void
      {
         if(this.isMathematical())
         {
            this.value = this.asInt + param1;
         }
      }
      
      public function get asInt() : int
      {
         return parseInt(this._value);
      }
      
      public function get asString() : String
      {
         return this._value.toString();
      }
      
      private function isMathematical() : Boolean
      {
         return this.asInt.toString() == this.asString;
      }
   }
}

