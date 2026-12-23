// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.homeland.map
{
   public class HomeLandDecorateLevelDefine implements HomeLandMapObjectLevelDefine
   {
      
      private var _level:int;
      
      private var _prosperity:int;
      
      private var _upgradeHlb:int;
      
      private var _upgradeHlb4Vip:int;
      
      public function HomeLandDecorateLevelDefine(param1:XML)
      {
         super();
         this._level = param1["level"];
         this._prosperity = param1["prosperity"];
         this._upgradeHlb = param1["upgradeHlb"];
         this._upgradeHlb4Vip = param1["upgradeHlb4Vip"];
      }
      
      public function get level() : int
      {
         return this._level;
      }
      
      public function get prosperity() : int
      {
         return this._prosperity;
      }
      
      public function get upgradeHlb() : int
      {
         return this._upgradeHlb;
      }
      
      public function get upgradeHlb4Vip() : int
      {
         return this._upgradeHlb4Vip;
      }
   }
}

