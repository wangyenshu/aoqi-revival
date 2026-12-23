// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.data
{
   import flash.utils.Dictionary;
   
   public class PetJob
   {
      
      private static const AT_PHYSICS:PetAttackType = PetAttackType.PHYSICS;
      
      private static const AT_MAGIC:PetAttackType = PetAttackType.MAGIC;
      
      private static const AT_SUPER_PHYSICS:PetAttackType = PetAttackType.SUPER_PHYSICS;
      
      private static const AT_SUPER_MAGIC:PetAttackType = PetAttackType.SUPER_MAGIC;
      
      private static const SPECIAL_CONSTRUCTORS:Object = {};
      
      private static var sLock:Boolean = true;
      
      private static var sValue:PetJob = null;
      
      private static var sValues:Vector.<PetJob> = new Vector.<PetJob>();
      
      private static var sMapOfId:Dictionary = new Dictionary();
      
      public static const CLAW:PetJob = enum__(1,"利爪",AT_PHYSICS);
      
      public static const MAGIC:PetJob = enum__(2,"魔法",AT_MAGIC);
      
      public static const SHOOT:PetJob = enum__(3,"射击",AT_PHYSICS);
      
      public static const CURE:PetJob = enum__(4,"治疗",AT_MAGIC);
      
      public static const BALANCE:PetJob = enum__(5,"平衡",AT_PHYSICS);
      
      public static const SHIELD:PetJob = enum__(6,"肉盾",AT_PHYSICS);
      
      public static const HERO_PHYSICS:PetJob = enum__(7,"英雄物理",AT_PHYSICS,"英雄");
      
      public static const HERO_MAGIC:PetJob = enum__(8,"英雄魔法",AT_MAGIC,"英雄");
      
      public static const SUMMONER_PHYSICS:PetJob = enum__(9,"召唤师物理",AT_PHYSICS,"召唤师");
      
      public static const SUMMONER_MAGIC:PetJob = enum__(10,"召唤师魔法",AT_MAGIC,"召唤师");
      
      public static const GIANT_PHYSICS:PetJob = enum__(11,"巨人物理",AT_PHYSICS,"巨人");
      
      public static const GIANT_MAGIC:PetJob = enum__(12,"巨人魔法",AT_MAGIC,"巨人");
      
      public static const WORLD_BOSS:PetJob = enum__(13,"世界BOSS",AT_PHYSICS);
      
      public static const DRAGOON_PHYSICS:PetJob = enum__(14,"龙骑物理",AT_PHYSICS,"龙骑");
      
      public static const DRAGOON_MAGIC:PetJob = enum__(15,"龙骑魔法",AT_MAGIC,"龙骑");
      
      public static const GOD_BOSS:PetJob = enum__(16,"神职BOSS",AT_SUPER_PHYSICS,"");
      
      public static const GOD_PHYSICS_ENERGIZEER:PetJob = enum__(17,"物理赋能师",AT_SUPER_PHYSICS,"赋能师");
      
      public static const GOD_MAGIC_ENERGIZEER:PetJob = enum__(18,"魔法赋能师",AT_SUPER_MAGIC,"赋能师");
      
      public static const GOD_PHYSICS_TRANSFORMER:PetJob = enum__(19,"物理元素师",AT_SUPER_PHYSICS,"元素师");
      
      public static const GOD_MAGIC_TRANSFORMER:PetJob = enum__(20,"魔法元素师",AT_SUPER_MAGIC,"元素师");
      
      public static const GOD_PHYSICS_SPEED:PetJob = enum__(21,"物理神速",AT_SUPER_PHYSICS,"神速");
      
      public static const GOD_PHYSICS_ATTACK:PetJob = enum__(22,"物理神攻",AT_SUPER_PHYSICS,"神攻");
      
      public static const GOD_PHYSICS_BALANCE:PetJob = enum__(23,"物理神平衡",AT_SUPER_PHYSICS,"神平衡");
      
      public static const GOD_PHYSICS_SHIELD:PetJob = enum__(24,"物理神盾",AT_SUPER_PHYSICS,"神盾");
      
      public static const GOD_PHYSICS_HERO:PetJob = enum__(25,"物理神英雄",AT_SUPER_PHYSICS,"神英雄");
      
      public static const GOD_PHYSICS_SUMMONER:PetJob = enum__(26,"物理神召唤师",AT_SUPER_PHYSICS,"神召唤师");
      
      public static const GOD_PHYSICS_GIANT:PetJob = enum__(27,"物理神巨人",AT_SUPER_PHYSICS,"神巨人");
      
      public static const GOD_PHYSICS_PSYCHICSER:PetJob = enum__(28,"物理神通灵师",AT_SUPER_PHYSICS,"通灵师");
      
      public static const GOD_PHYSICS_SUPER_HERO:PetJob = enum__(29,"物理超级英雄",AT_SUPER_PHYSICS,"超级英雄");
      
      public static const RESERVE_7:PetJob = enum__(30,"备用7",null,"");
      
      public static const GOD_MAGIC_SPEED:PetJob = enum__(31,"魔法神速",AT_SUPER_MAGIC,"神速");
      
      public static const GOD_MAGIC_ATTACK:PetJob = enum__(32,"魔法神攻",AT_SUPER_MAGIC,"神攻");
      
      public static const GOD_MAGIC_BALANCE:PetJob = enum__(33,"魔法神平衡",AT_SUPER_MAGIC,"神平衡");
      
      public static const GOD_MAGIC_SHIELD:PetJob = enum__(34,"魔法神盾",AT_SUPER_MAGIC,"神盾");
      
      public static const GOD_MAGIC_HERO:PetJob = enum__(35,"魔法神英雄",AT_SUPER_MAGIC,"神英雄");
      
      public static const GOD_MAGIC_SUMMONER:PetJob = enum__(36,"魔法神召唤师",AT_SUPER_MAGIC,"神召唤师");
      
      public static const GOD_MAGIC_GIANT:PetJob = enum__(37,"魔法神巨人",AT_SUPER_MAGIC,"神巨人");
      
      public static const GOD_MAGIC_PSYCHICSER:PetJob = enum__(38,"魔法神通灵师",AT_SUPER_MAGIC,"通灵师");
      
      public static const GOD_MAGIC_SUPER_HERO:PetJob = enum__(39,"魔法超级英雄",AT_SUPER_MAGIC,"超级英雄");
      
      public static const GOD_PHYSICS_ALMIGHTY:PetJob = enum__(40,"物理天觉者",AT_SUPER_PHYSICS,"天觉者");
      
      public static const GOD_MAGIC_ALMIGHTY:PetJob = enum__(41,"魔法天觉者",AT_SUPER_MAGIC,"天觉者");
      
      public static const GOD_PHYSICS_SELF_TRANSFORMER:PetJob = enum__(42,"物理幻元师",AT_SUPER_PHYSICS,"幻元师");
      
      public static const GOD_MAGIC_SELF_TRANSFORMER:PetJob = enum__(43,"魔法幻元师",AT_SUPER_MAGIC,"幻元师");
      
      public static const FUSION_JOBS:Array = [{
         "jobs":[[26,36],[29,39]],
         "name":"召唤英雄"
      },{
         "jobs":[[19,20],[26,36]],
         "name":"元素召唤"
      },{
         "jobs":[[19,20],[29,39]],
         "name":"元素英雄"
      },{
         "jobs":[[19,20],[28,38]],
         "name":"元素通灵"
      },{
         "jobs":[[17,18],[28,38]],
         "name":"赋能通灵"
      },{
         "jobs":[[17,18],[26,36]],
         "name":"赋能召唤"
      },{
         "jobs":[[42,43],[28,38]],
         "name":"幻元通灵"
      }];
      
      private var _index:int;
      
      private var _name:String;
      
      private var _nameS:String;
      
      private var _id:int;
      
      private var _attackType:PetAttackType;
      
      public function PetJob(param1:Object = null)
      {
         var _loc2_:String = null;
         var _loc3_:Function = null;
         super();
         if(sLock)
         {
            throw new Error("Can\'t not construct outer.");
         }
         if(param1 != null)
         {
            for(_loc2_ in param1)
            {
               _loc3_ = SPECIAL_CONSTRUCTORS[_loc2_];
               if(_loc3_ != null)
               {
                  if(_loc3_.length == 1)
                  {
                     this["_" + _loc2_] = _loc3_(param1[_loc2_]);
                  }
                  else
                  {
                     if(_loc3_.length != 2)
                     {
                        throw new Error("Not support constructor with params length: " + _loc3_.length);
                     }
                     this["_" + _loc2_] = _loc3_(this,param1[_loc2_]);
                  }
               }
               else
               {
                  this["_" + _loc2_] = param1[_loc2_];
               }
            }
         }
      }
      
      public static function values() : Vector.<PetJob>
      {
         return sValues.concat();
      }
      
      public static function valuesOfAttackType(param1:PetAttackType) : Vector.<PetJob>
      {
         var _loc3_:PetJob = null;
         var _loc2_:Vector.<PetJob> = new Vector.<PetJob>();
         for each(_loc3_ in sValues)
         {
            if(_loc3_._attackType == param1)
            {
               _loc2_.push(_loc3_);
            }
         }
         return _loc2_;
      }
      
      public static function valueOf(param1:int) : PetJob
      {
         if(param1 >= 0 && param1 < sValues.length)
         {
            return sValues[param1];
         }
         return null;
      }
      
      public static function valueOfId(param1:int) : PetJob
      {
         return sMapOfId[param1];
      }
      
      private static function enum__(param1:int, param2:String, param3:PetAttackType, param4:String = null) : PetJob
      {
         sLock = false;
         sValue = new PetJob();
         sValue._id = param1;
         sValue._name = param2;
         sValue._nameS = param4;
         sValue._attackType = param3;
         sValue._index = sValues.length;
         sLock = true;
         sValues.push(sValue);
         sMapOfId[param1] = sValue;
         return sValue;
      }
      
      public static function getJobName(param1:Array) : String
      {
         var useful:Array = null;
         var i:int = 0;
         var fJob:Object = null;
         var primeJobs:Array = param1;
         useful = primeJobs.filter(function(param1:int, ... rest):Boolean
         {
            return param1 > 0;
         });
         if(useful.length > 1)
         {
            i = 0;
            while(i < FUSION_JOBS.length)
            {
               fJob = FUSION_JOBS[i];
               if(fJob["jobs"].length == useful.length && Boolean(fJob["jobs"].every(function(param1:Array, ... rest):Boolean
               {
                  var jobCluster:Array = param1;
                  var _:Array = rest;
                  return jobCluster.some(function(param1:int, ... rest):Boolean
                  {
                     return useful.indexOf(param1) != -1;
                  });
               })))
               {
                  return fJob["name"];
               }
               i++;
            }
         }
         return useful.map(function(param1:int, ... rest):String
         {
            return valueOfId(param1).nameS;
         }).join("+");
      }
      
      public function get index() : int
      {
         return this._index;
      }
      
      public function get name() : String
      {
         return this._name;
      }
      
      public function get nameS() : String
      {
         if(this._nameS == null)
         {
            return this._name;
         }
         return this._nameS;
      }
      
      public function get id() : int
      {
         return this._id;
      }
      
      public function get attackType() : PetAttackType
      {
         return this._attackType;
      }
      
      public function isGodJob() : Boolean
      {
         return this._attackType == AT_SUPER_PHYSICS || this._attackType == AT_SUPER_MAGIC;
      }
      
      public function toString() : String
      {
         return "[PetJob index: " + this._index + ", name: " + this._name + "]";
      }
      
      public function isSimilarTo(param1:PetJob) : Boolean
      {
         return this.nameS == param1.nameS;
      }
   }
}

