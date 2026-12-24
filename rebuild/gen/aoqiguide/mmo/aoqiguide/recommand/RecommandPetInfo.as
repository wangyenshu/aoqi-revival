// LATER: decompiled from the live aoqiguide/aoqiguideservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.aoqiguide.recommand
{
   public class RecommandPetInfo
   {
      
      private var _jobIdx:int;
      
      private var _jobDesc:String;
      
      private var _petRaceIds:Array;
      
      public function RecommandPetInfo(param1:int, param2:String, param3:Array)
      {
         super();
         this._jobIdx = param1;
         this._jobDesc = param2;
         this._petRaceIds = param3;
      }
      
      public function get jobIdx() : int
      {
         return this._jobIdx;
      }
      
      public function get jobDesc() : String
      {
         return this._jobDesc;
      }
      
      public function get petRaceIds() : Array
      {
         return this._petRaceIds;
      }
   }
}

