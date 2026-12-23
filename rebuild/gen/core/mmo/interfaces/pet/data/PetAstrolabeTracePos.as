// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.data
{
   import mmo.interfaces.astrolabe.enum.AstrolabeTraceLocatedType;
   
   public class PetAstrolabeTracePos
   {
      
      private var _chainIndex:int;
      
      private var _locatedType:AstrolabeTraceLocatedType;
      
      public function PetAstrolabeTracePos(param1:PetAstrolabeTraceSlot)
      {
         super();
         this._chainIndex = param1.chainIndex;
         this._locatedType = param1.getTraceDefine().locatedType;
      }
      
      public function get chainIndex() : int
      {
         return this._chainIndex;
      }
      
      public function get locatedType() : AstrolabeTraceLocatedType
      {
         return this._locatedType;
      }
      
      public function isSameAs(param1:PetAstrolabeTracePos) : Boolean
      {
         if(param1 != null)
         {
            return param1.chainIndex == this.chainIndex && param1.locatedType == this.locatedType;
         }
         return false;
      }
   }
}

