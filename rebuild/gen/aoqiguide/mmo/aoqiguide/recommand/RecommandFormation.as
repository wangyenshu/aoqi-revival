// LATER: decompiled from the live aoqiguide/aoqiguideservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.aoqiguide.recommand
{
   public class RecommandFormation
   {
      
      private var _forId:int;
      
      private var _forLevel:int;
      
      private var _forPs:String;
      
      private var _petArr:Array;
      
      public function RecommandFormation(param1:int, param2:int, param3:String, param4:Array)
      {
         super();
         this._forId = param1;
         this._forLevel = param2;
         this._forPs = param3;
         this._petArr = param4;
      }
      
      public static function parseFormationInfo(param1:Object) : RecommandFormation
      {
         return new RecommandFormation(param1.cf.id,param1.cf.lv,param1.cf.ps,param1.cl);
      }
      
      public function get forId() : int
      {
         return this._forId;
      }
      
      public function get forLevel() : int
      {
         return this._forLevel;
      }
      
      public function get forPs() : String
      {
         return this._forPs;
      }
      
      public function get petArr() : Array
      {
         return this._petArr;
      }
   }
}

