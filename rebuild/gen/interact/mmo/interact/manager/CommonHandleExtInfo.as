// LATER: decompiled from the live interact/interactservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.interact.manager
{
   public class CommonHandleExtInfo extends InteractExtInfo
   {
      
      private var _evts:Array;
      
      public function CommonHandleExtInfo(param1:XML)
      {
         super(param1);
         this._evts = String(param1.@evt).split(",");
      }
      
      public function get evts() : Array
      {
         return this._evts;
      }
   }
}

