// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.homeland.map
{
   public class HomeLandFacilityLevelDefine implements HomeLandMapObjectLevelDefine
   {
      
      private var _level:int;
      
      private var _prosperity:int;
      
      private var _upgradeTaskNum:int;
      
      private var _upgradeCommonHlb:int;
      
      private var _bonusCds:Vector.<int>;
      
      private var _hlbs:Vector.<int>;
      
      private var _sgbs:Vector.<int>;
      
      private var _commonHlbs:Vector.<int>;
      
      public function HomeLandFacilityLevelDefine(param1:XML)
      {
         super();
         this._level = param1["level"];
         this._prosperity = param1["prosperity"];
         this._upgradeTaskNum = param1["upgradeTaskNum"];
         this._upgradeCommonHlb = param1["upgradeCommonHlb"];
         this._bonusCds = Vector.<int>(String(param1["bonusCds"]).split(","));
         this._hlbs = Vector.<int>(String(param1["hlbs"]).split(","));
         this._sgbs = Vector.<int>(String(param1["sgbs"]).split(","));
         this._commonHlbs = Vector.<int>(String(param1["commonHlbs"]).split(","));
      }
      
      public function get level() : int
      {
         return this._level;
      }
      
      public function get prosperity() : int
      {
         return this._prosperity;
      }
      
      public function get upgradeTaskNum() : int
      {
         return this._upgradeTaskNum;
      }
      
      public function get upgradeCommonHlb() : int
      {
         return this._upgradeCommonHlb;
      }
      
      public function get bonusCds() : Vector.<int>
      {
         return this._bonusCds;
      }
      
      public function get hlbs() : Vector.<int>
      {
         return this._hlbs;
      }
      
      public function get sgbs() : Vector.<int>
      {
         return this._sgbs;
      }
      
      public function get commonHlbs() : Vector.<int>
      {
         return this._commonHlbs;
      }
   }
}

