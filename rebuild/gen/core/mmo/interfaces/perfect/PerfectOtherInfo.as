// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.perfect
{
   public class PerfectOtherInfo
   {
      
      private var _commendStargod:Array;
      
      private var _commendStudy:Array;
      
      public function PerfectOtherInfo(param1:Array, param2:Array)
      {
         super();
         this._commendStargod = param1;
         this._commendStudy = param2;
      }
      
      public function set commendStargod(param1:Array) : void
      {
         this._commendStargod = param1;
      }
      
      public function get commendStargod() : Array
      {
         return this._commendStargod;
      }
      
      public function set commendStudy(param1:Array) : void
      {
         this._commendStudy = param1;
      }
      
      public function get commendStudy() : Array
      {
         return this._commendStudy;
      }
   }
}

