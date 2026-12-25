// LATER: decompiled from the live petcollectionv4/petcollection.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.petcollectionv4.other
{
   import mmo.common.helper.ActUtil;
   
   public class Pcv4Relatives
   {
      
      private var _titles:Array;
      
      private var _hints:Array;
      
      private var _ids:Array;
      
      public function Pcv4Relatives(param1:String)
      {
         super();
         this.init(param1);
      }
      
      private function init(param1:String) : void
      {
         var str:String = param1;
         this._titles = [];
         this._hints = [];
         this._ids = [];
         str.split(",").forEach(function(param1:String, ... rest):void
         {
            var sGroup:String = param1;
            var _:Array = rest;
            _titles.push(sGroup.split(":")[0]);
            _hints.push(sGroup.split(":")[1]);
            _ids.push(sGroup.split(":")[2].split("#").map(function(param1:String, ... rest):Number
            {
               return parseInt(param1);
            }));
         });
      }
      
      public function forEachGroup(param1:Function) : void
      {
         var func:Function = param1;
         this._titles.forEach(function(param1:String, param2:int, ... rest):void
         {
            ActUtil.applyCallback(func,[param1,_hints[param2],_ids[param2]]);
         });
      }
   }
}

