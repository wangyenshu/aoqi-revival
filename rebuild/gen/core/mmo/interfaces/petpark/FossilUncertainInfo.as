// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.petpark
{
   public class FossilUncertainInfo
   {
      
      private var _sequenceId:int;
      
      private var _fossilId:int;
      
      public function FossilUncertainInfo()
      {
         super();
      }
      
      public function setInfo(param1:int, param2:int) : void
      {
         this._sequenceId = param1;
         this._fossilId = param2;
      }
      
      public function set sequenceId(param1:int) : void
      {
         this._sequenceId = param1;
      }
      
      public function get sequenceId() : int
      {
         return this._sequenceId;
      }
      
      public function get fossilId() : int
      {
         return this._fossilId;
      }
   }
}

