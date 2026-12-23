// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.battle.data
{
   import mmo.interfaces.battle.consts.SkillResultKeys;
   
   public class SkillResult
   {
      
      private var _nTargetTeamId:int;
      
      private var _nTargetPlayerName:String;
      
      private var _nTargerCharacterId:int;
      
      private var _bMiss:Boolean;
      
      private var _bImmunity:Boolean;
      
      private var _bBlock:Boolean;
      
      private var _bCritical:Boolean;
      
      private var _bCounter:Boolean;
      
      private var _bEffect:Boolean;
      
      private var _skillNumResult:SkillNumResult;
      
      private var _roundResult:RoundResult;
      
      public function SkillResult()
      {
         super();
      }
      
      public static function parseServerResponce(param1:Object, param2:Boolean, param3:RoundResult) : SkillResult
      {
         var _loc4_:SkillResult = new SkillResult();
         _loc4_._roundResult = param3;
         _loc4_._nTargetTeamId = param1[SkillResultKeys.TARGET_TEAM_ID] ^ (param2 ? 1 : 0);
         _loc4_._nTargetPlayerName = param1[SkillResultKeys.TARGET_PLAYER_NAME];
         _loc4_._nTargerCharacterId = param1[SkillResultKeys.TARGET_CHARACTER_ID] == null ? RepresentRoundResult.REPRESENTER_SOURCE_CHARACTER_ID : int(param1[SkillResultKeys.TARGET_CHARACTER_ID]);
         _loc4_._bMiss = !param1[SkillResultKeys.HIT];
         _loc4_._bImmunity = param1[SkillResultKeys.IMMUNITY];
         _loc4_._bBlock = param1[SkillResultKeys.BLOCK];
         _loc4_._bCritical = param1[SkillResultKeys.CRITICAL];
         _loc4_._bCounter = param1[SkillResultKeys.COUNTER];
         _loc4_._bEffect = param1[SkillResultKeys.EFFECT];
         _loc4_._skillNumResult = SkillNumResult.parseServerResponce(param1.tn,null,_loc4_);
         return _loc4_;
      }
      
      public static function genCounterResult(param1:int, param2:String, param3:int, param4:SkillNumResult, param5:RoundResult) : SkillResult
      {
         var _loc6_:SkillResult = new SkillResult();
         _loc6_._roundResult = param5;
         _loc6_._nTargetTeamId = param1;
         _loc6_._nTargetPlayerName = param2;
         _loc6_._nTargerCharacterId = param3;
         _loc6_._bMiss = false;
         _loc6_._bImmunity = false;
         _loc6_._bBlock = false;
         _loc6_._bCritical = false;
         _loc6_._bCounter = false;
         _loc6_._bEffect = true;
         if(param4 != null)
         {
            _loc6_._skillNumResult = param4.reverseToCounterNumResult(null,_loc6_);
         }
         return _loc6_;
      }
      
      public function get roundResult() : RoundResult
      {
         return this._roundResult;
      }
      
      public function get targetTeamId() : int
      {
         return this._nTargetTeamId;
      }
      
      public function get targetPlayerName() : String
      {
         return this._nTargetPlayerName;
      }
      
      public function get targetCharacterId() : int
      {
         return this._nTargerCharacterId;
      }
      
      public function get miss() : Boolean
      {
         return this._bMiss;
      }
      
      public function get immunity() : Boolean
      {
         return this._bImmunity;
      }
      
      public function get block() : Boolean
      {
         return this._bBlock;
      }
      
      public function get critical() : Boolean
      {
         return this._bCritical;
      }
      
      public function get counter() : Boolean
      {
         return this._bCounter;
      }
      
      public function get effect() : Boolean
      {
         return this._bEffect;
      }
      
      public function get numResult() : SkillNumResult
      {
         return this._skillNumResult;
      }
      
      public function fillWithMaxChangeSetId() : void
      {
         this._skillNumResult.fillWithMaxChangeSetId();
      }
      
      public function makeAllInSameChangeSetId() : void
      {
         this._skillNumResult.makeAllInSameChangeSetId();
      }
   }
}

