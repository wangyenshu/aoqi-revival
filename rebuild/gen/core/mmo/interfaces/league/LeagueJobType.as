// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.league
{
   import mmo.region.Translator;
   
   public class LeagueJobType
   {
      
      private static const LIST:Array = [];
      
      public static const LEADER:LeagueJobType = _enum(0,"首领",1,1,int.MIN_VALUE);
      
      public static const ASSISTANT_LEADER:LeagueJobType = _enum(1,"副首领",2,2,1);
      
      public static const NORMAL:LeagueJobType = _enum(2,"普通成员",-1,10,int.MAX_VALUE);
      
      public static const ELDER:LeagueJobType = _enum(3,"长老",4,3,2);
      
      private var _type:int;
      
      private var _desc:String;
      
      private var _numLimit:int;
      
      private var _serverId:int;
      
      private var _priority:int;
      
      public function LeagueJobType(param1:int, param2:String, param3:int, param4:int, param5:int)
      {
         super();
         this._type = param1;
         this._desc = Translator.translate(param2);
         this._numLimit = param3;
         this._serverId = param4;
         this._priority = param5;
      }
      
      private static function _enum(param1:int, param2:String, param3:int, param4:int, param5:int) : LeagueJobType
      {
         var _loc6_:LeagueJobType = new LeagueJobType(param1,param2,param3,param4,param5);
         LIST.push(_loc6_);
         return _loc6_;
      }
      
      public static function get allJobType() : Array
      {
         return LIST.concat();
      }
      
      public static function getJobTypeByServerId(param1:int) : LeagueJobType
      {
         var _loc2_:LeagueJobType = null;
         for each(_loc2_ in LIST)
         {
            if(_loc2_.serverId == param1)
            {
               return _loc2_;
            }
         }
         return null;
      }
      
      public static function getJobType(param1:int) : LeagueJobType
      {
         var _loc2_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < LIST.length)
         {
            if(param1 == LIST[_loc2_].type)
            {
               return LIST[_loc2_];
            }
            _loc2_++;
         }
         return null;
      }
      
      public function get type() : int
      {
         return this._type;
      }
      
      public function get desc() : String
      {
         return this._desc;
      }
      
      public function get numLimit() : int
      {
         return this._numLimit;
      }
      
      public function get serverId() : int
      {
         return this._serverId;
      }
      
      public function get priority() : int
      {
         return this._priority;
      }
      
      public function equals(param1:int) : Boolean
      {
         return this._type == param1;
      }
      
      public function toString() : String
      {
         return this.desc;
      }
   }
}

