// LATER: decompiled from the live battle/battle.swf (the 2014 copy is lost), written by tools/gen_module.py.
// REVIVAL: patched (tools/data/module-patches.json): the key of a fighter's cached figure is made without JSON (not in the 2014 player's API).
package mmo.battle.util
{
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.system.ApplicationDomain;
   import mmo.battle.consts.BufferConsts;
   import mmo.battle.entity.BattleBase;
   import mmo.battle.entity.BattleSimpleResManager;
   import mmo.common.DisplayUtil;
   import mmo.interfaces.battle.consts.AvatarActionDefine;
   import mmo.interfaces.battle.data.BattleFlow;
   import mmo.interfaces.battle.data.BattleInfo;
   import mmo.interfaces.battle.data.BattleUnit;
   import mmo.interfaces.battle.data.FightPetDragonInfo;
   import mmo.interfaces.battle.data.FighterInfo;
   import mmo.interfaces.battle.data.PlayerInfo;
   import mmo.interfaces.battle.data.RepresentRoundResult;
   import mmo.interfaces.battle.data.RoundResult;
   import mmo.interfaces.battle.data.SkillNumResult;
   import mmo.interfaces.battle.data.SkillNumUnitTransform;
   import mmo.interfaces.battle.data.SkillResult;
   import mmo.interfaces.battle.data.TeamInfo;
   import mmo.interfaces.battleconfig.IBattleConfig;
   import mmo.interfaces.battleconfig.consts.SkillTypes;
   import mmo.interfaces.battleconfig.define.BufferExecuteDefine;
   import mmo.interfaces.battleconfig.define.SkillDefine;
   import mmo.interfaces.battleconfig.define.SkillExecuteDefine;
   import mmo.loader.LoaderContainer;
   import mmo.loader.SpineLoader;
   import spine.flash.SkeletonMovieClip;
   
   public class BattleActionCacheSupport
   {
      
      private static const ACTION_FILE_PREFIX:String = "battleaction/action";
      
      private static const CACHE_ACTION_FRAMES:Array = [AvatarActionDefine.STAND,AvatarActionDefine.BE_HIT];
      
      private static const CACHE_COMMON_EFFECT_CLASSES:Array = ["mmo.battle.common.Effect10002"];
      
      private var _content:Object;
      
      private var _downloadList:Array;
      
      private var _callback:Function;
      
      private var _actionCacheContainer:Sprite;
      
      private var _actionCacheFrameListener:Function;
      
      public function BattleActionCacheSupport(param1:Object, param2:Array)
      {
         super();
         this._content = param1;
         this._downloadList = param2;
      }
      
      private static function collect(param1:Object) : Object
      {
         var _loc10_:BattleUnit = null;
         var _loc11_:Object = null;
         var _loc12_:TeamInfo = null;
         var _loc13_:String = null;
         var _loc14_:PlayerInfo = null;
         var _loc15_:FighterInfo = null;
         var _loc16_:RoundResult = null;
         var _loc17_:Array = null;
         var _loc18_:SkillResult = null;
         var _loc19_:SkillNumResult = null;
         var _loc20_:Object = null;
         var _loc21_:Array = null;
         var _loc22_:SkillResult = null;
         var _loc23_:int = 0;
         var _loc24_:SkillDefine = null;
         var _loc25_:int = 0;
         var _loc26_:int = 0;
         var _loc27_:SkillResult = null;
         var _loc28_:* = undefined;
         var _loc29_:SkillNumUnitTransform = null;
         var _loc30_:Object = null;
         var _loc31_:Object = null;
         var _loc32_:int = 0;
         var _loc33_:SkillExecuteDefine = null;
         var _loc34_:SkillDefine = null;
         var _loc2_:Object = {
            "framesByFace":{},
            "backgroundsByFace":{}
         };
         var _loc3_:BattleInfo = BattleContentUtil.getContentProperty(param1,BattleContentUtil.PN_BATTLE_INFO);
         var _loc4_:BattleFlow = BattleContentUtil.getContentProperty(param1,BattleContentUtil.PN_BATTLE_FLOW);
         var _loc5_:IBattleConfig = BattleContentUtil.getContentProperty(param1,BattleContentUtil.PN_BATTLE_CONFIG);
         var _loc6_:ApplicationDomain = BattleContentUtil.getContentProperty(param1,BattleContentUtil.PN_DOMAIN);
         var _loc7_:BattleSimpleResManager = BattleContentUtil.getContentProperty(param1,BattleContentUtil.SIMPLE_RES_DATA);
         var _loc8_:BattleBase = BattleContentUtil.getContentProperty(param1,BattleContentUtil.PN_BATTLE);
         if(_loc3_ == null || _loc4_ == null || _loc5_ == null || _loc6_ == null || _loc7_ == null || _loc8_ == null)
         {
            return _loc2_;
         }
         if(_loc8_.battleResult.battleParams != null && (_loc8_.battleResult.battleParams.injectionBeforeStartBattleFlow != null || _loc8_.battleResult.battleParams.injectionWhenSpecSkillNum != null))
         {
            return _loc2_;
         }
         var _loc9_:int = -1;
         for each(_loc10_ in _loc4_.battleUnits)
         {
            if(_loc10_.roundResults.length > 0)
            {
               if(_loc9_ != -1 && _loc9_ != _loc10_.battleLineIndex)
               {
                  return _loc2_;
               }
               _loc9_ = int(_loc10_.battleLineIndex);
            }
         }
         _loc11_ = {};
         loop1:
         for each(_loc12_ in _loc3_.teamInfos)
         {
            var _loc37_:int = 0;
            var _loc38_:* = _loc12_.playerInfos;
            loop2:
            while(true)
            {
               for each(_loc14_ in _loc38_)
               {
                  for each(_loc15_ in _loc14_.fighterInfos)
                  {
                     if(Boolean(_loc15_.isChaser) || !BattleActionCacheSupport.isStandardAvatar(_loc15_.faceId,_loc5_,_loc6_))
                     {
                        break loop2;
                     }
                     _loc11_[BattleActionCacheSupport.getFighterKey(_loc12_.teamId,_loc14_.playerName,_loc15_.id)] = {
                        "face":_loc15_.faceId,
                        "normal":_loc15_.normalSkill,
                        "race":_loc15_.raceId,
                        "initialRace":_loc15_.raceId,
                        "unique":_loc15_.uniqueSkill,
                        "superUnique":_loc15_.superUniqueSkill,
                        "buffs":(_loc15_.initBufferIds == null ? [] : _loc15_.initBufferIds.concat()),
                        "known":true,
                        "simple":_loc7_.isSimpleRes || _loc7_.checkShouldBeSimpleResByRaceId(_loc15_.getShowRaceIdWithOrigin()) || _loc7_.isOnlyEnemySimpleRes && !BattleSimpleResManager.isMyFormationByUsername(_loc14_.playerName),
                        "flipped":_loc12_.teamId == 1
                     };
                  }
               }
               continue loop1;
            }
            return _loc2_;
         }
         loop3:
         for each(_loc10_ in _loc4_.battleUnits)
         {
            _loc37_ = 0;
            _loc38_ = _loc10_.roundResults;
            loop5:
            while(true)
            {
               for each(_loc16_ in _loc38_)
               {
                  _loc17_ = [_loc16_.sourceSkillNumResult];
                  for each(_loc18_ in _loc16_.targetSkillResults.concat(_loc16_.targetRepresenterResults))
                  {
                     _loc17_.push(_loc18_.numResult);
                  }
                  for each(_loc19_ in _loc17_)
                  {
                     if(_loc19_ != null)
                     {
                        for each(_loc28_ in _loc19_.allBeforeNumUnit.concat(_loc19_.allAfterNumUnit))
                        {
                           _loc29_ = _loc28_ as SkillNumUnitTransform;
                           if(_loc29_ != null && !BattleActionCacheSupport.isStandardAvatar(_loc29_.curFaceId,_loc5_,_loc6_))
                           {
                              break loop5;
                           }
                        }
                     }
                  }
                  _loc20_ = _loc11_[BattleActionCacheSupport.getFighterKey(_loc16_.sourceTeamId,_loc16_.sourcePlayerName,_loc16_.sourceCharacterId)];
                  _loc21_ = [{
                     "state":_loc20_,
                     "num":_loc16_.sourceSkillNumResult
                  }];
                  for each(_loc22_ in _loc16_.targetSkillResults.concat(_loc16_.targetRepresenterResults))
                  {
                     _loc30_ = _loc11_[BattleActionCacheSupport.getFighterKey(_loc22_.targetTeamId,_loc22_.targetPlayerName,_loc22_.targetCharacterId)];
                     for each(_loc31_ in _loc21_)
                     {
                        if(_loc30_ != null && _loc31_.state == _loc30_)
                        {
                           _loc30_.known = false;
                        }
                     }
                     _loc21_.push({
                        "state":_loc30_,
                        "num":_loc22_.numResult
                     });
                  }
                  _loc23_ = int(_loc16_.skillId);
                  _loc24_ = null;
                  if(Boolean(!(_loc16_ is RepresentRoundResult) && _loc20_ != null) && Boolean(_loc20_.known) && _loc20_.race == _loc20_.initialRace)
                  {
                     _loc32_ = int(_loc5_.getComboTargetSkillIds(_loc23_,_loc20_.buffs));
                     if(_loc32_ > 0)
                     {
                        _loc23_ = _loc32_;
                     }
                     _loc24_ = _loc5_.getSkillDefineById(_loc23_);
                     if(_loc24_ != null && Boolean(_loc16_.isLastRound) && Boolean(_loc24_.hasLastEffect))
                     {
                        _loc24_ = _loc5_.getLastSkillDefineById(_loc23_);
                     }
                  }
                  BattleActionCacheSupport.applyPhase(_loc21_,true,_loc5_);
                  _loc25_ = 0;
                  _loc26_ = 0;
                  _loc27_ = null;
                  for each(_loc22_ in _loc16_.targetSkillResults)
                  {
                     if(_loc22_.counter)
                     {
                        _loc26_++;
                     }
                     if(_loc22_.effect)
                     {
                        _loc25_++;
                        _loc27_ = _loc22_;
                     }
                  }
                  if(_loc16_ is RepresentRoundResult)
                  {
                     BattleActionCacheSupport.collectRepresenter(_loc16_,_loc3_,_loc5_,_loc6_,_loc2_,_loc25_ > 0);
                  }
                  else
                  {
                     _loc33_ = _loc5_.getSkillExecutDefine(_loc16_.skillExecuteCode);
                     if(_loc33_ != null && _loc33_.type != SkillExecuteDefine.TYPE_ATTACK_DISABLE && _loc24_ != null)
                     {
                        if(_loc20_ != null && Boolean(_loc20_.known))
                        {
                           if((_loc24_.type == SkillTypes.CLOSE || _loc24_.type2 != SkillTypes.SUMMON) && (_loc16_.targetSkillResults.length > 0 || _loc16_.skillExecuteCode == SkillExecuteDefine.TYPE_NORMAL) && (_loc23_ == _loc20_.unique || _loc23_ == _loc20_.superUnique))
                           {
                              BattleActionCacheSupport.removeBuff(_loc20_.buffs,_loc5_.getPowerFullBuffId(_loc20_.race));
                           }
                           if(_loc25_ > 0 && !_loc20_.simple)
                           {
                              BattleActionCacheSupport.addAction(_loc20_.face,_loc24_.actionFrame,_loc20_.flipped,true,true,_loc2_);
                           }
                        }
                        if(_loc24_.type == SkillTypes.CLOSE && _loc25_ == 1 && _loc26_ == 1 && Boolean(_loc27_.counter))
                        {
                           _loc30_ = _loc11_[BattleActionCacheSupport.getFighterKey(_loc27_.targetTeamId,_loc27_.targetPlayerName,_loc27_.targetCharacterId)];
                           if(_loc30_ != null && Boolean(_loc30_.known))
                           {
                              _loc34_ = _loc5_.getSkillDefineById(_loc30_.normal);
                              if(_loc34_ != null)
                              {
                                 BattleActionCacheSupport.addAction(_loc30_.face,_loc34_.actionFrame,_loc30_.flipped,!_loc30_.simple,true,_loc2_);
                              }
                           }
                        }
                     }
                  }
                  BattleActionCacheSupport.applyPhase(_loc21_,false,_loc5_);
               }
               continue loop3;
            }
            return {
               "framesByFace":{},
               "backgroundsByFace":{}
            };
         }
         for(_loc13_ in _loc2_.framesByFace)
         {
            if(!BattleActionCacheSupport.isStandardAvatar(parseInt(_loc13_),_loc5_,_loc6_))
            {
               return {
                  "framesByFace":{},
                  "backgroundsByFace":{}
               };
            }
         }
         return _loc2_;
      }
      
      private static function getFighterKey(param1:int, param2:String, param3:int) : String
      {
         return [param1,param2,param3].join("|");
      }
      
      private static function isStandardAvatar(param1:int, param2:IBattleConfig, param3:ApplicationDomain) : Boolean
      {
         return param2.getBattleAvatarDefineById(param1) != null || !param3.hasDefinition("mmo.battle.avatar.ext.BattleAvatar" + param1);
      }
      
      private static function applyPhase(param1:Array, param2:Boolean, param3:IBattleConfig) : void
      {
         var _loc5_:Object = null;
         var _loc6_:Object = null;
         var _loc7_:SkillNumResult = null;
         var _loc8_:Array = null;
         var _loc9_:String = null;
         var _loc10_:Array = null;
         var _loc11_:* = undefined;
         var _loc12_:Array = null;
         var _loc13_:int = 0;
         var _loc14_:int = 0;
         var _loc15_:SkillNumUnitTransform = null;
         var _loc4_:Boolean = false;
         for each(_loc5_ in param1)
         {
            _loc6_ = _loc5_.state;
            _loc7_ = _loc5_.num as SkillNumResult;
            if(!(_loc6_ == null || _loc7_ == null))
            {
               _loc8_ = _loc7_.getAllChangeSetIdArrValueByProName(param2 ? SkillNumResult.beforeDisplayBuff_Key : SkillNumResult.afterDisplayBuff_Key);
               for each(_loc9_ in _loc8_)
               {
                  _loc12_ = _loc9_.split("_");
                  _loc13_ = parseInt(_loc12_[0]);
                  _loc14_ = parseInt(_loc12_[1]);
                  if(param3.getBufferDefineById(_loc14_) == null || param3.getBufferDefineById(_loc14_).buffWaitType > 0)
                  {
                     _loc4_ = true;
                  }
                  if(_loc13_ == BufferConsts.BuffDisplayType_APPEAR)
                  {
                     _loc6_.buffs.push(_loc14_);
                  }
                  else if(_loc13_ == BufferConsts.BuffDisplayType_CLEAR)
                  {
                     BattleActionCacheSupport.removeBuff(_loc6_.buffs,_loc14_);
                  }
                  else
                  {
                     _loc6_.known = false;
                  }
               }
               _loc10_ = _loc7_.getAllChangeSetIdArrValueByProName(param2 ? SkillNumResult.beforeNumUnit_Key : SkillNumResult.afterNumUnit_Key);
               for each(_loc11_ in _loc10_)
               {
                  _loc15_ = _loc11_ as SkillNumUnitTransform;
                  if(_loc15_ != null)
                  {
                     _loc6_.face = _loc15_.curFaceId;
                     _loc6_.normal = _loc15_.normalSkillId;
                     _loc6_.race = _loc15_.curRaceId;
                     _loc6_.unique = _loc15_.uniqueSkillId == 0 ? _loc15_.superUniqueSkillId : _loc15_.uniqueSkillId;
                  }
               }
            }
         }
         if(_loc4_)
         {
            for each(_loc5_ in param1)
            {
               if(_loc5_.state != null)
               {
                  _loc5_.state.known = false;
               }
            }
         }
      }
      
      private static function removeBuff(param1:Array, param2:int) : void
      {
         var _loc3_:int = param1.indexOf(param2);
         if(_loc3_ != -1)
         {
            param1.splice(_loc3_,1);
         }
      }
      
      private static function collectRepresenter(param1:RoundResult, param2:BattleInfo, param3:IBattleConfig, param4:ApplicationDomain, param5:Object, param6:Boolean) : void
      {
         var _loc10_:PlayerInfo = null;
         var _loc11_:Boolean = false;
         var _loc12_:FightPetDragonInfo = null;
         var _loc7_:BufferExecuteDefine = param3.getBufferExecutDefine(param1.executeBufferId);
         if(_loc7_ == null || _loc7_.actionResId <= 0 || !BattleActionCacheSupport.isStandardAvatar(_loc7_.actionResId,param3,param4))
         {
            return;
         }
         if(param1.sourceSkillNumResult != null && param1.sourceSkillNumResult.allBeforeNumUnit.length > 0)
         {
            return;
         }
         var _loc8_:int = int(_loc7_.skillId);
         if(param1.executePetDragonIds.length > 0)
         {
            _loc10_ = param2.getTeamInfoById(param1.sourceTeamId).getPlayerInfoByName(param1.sourcePlayerName);
            _loc11_ = false;
            for each(_loc12_ in _loc10_.fightPetDragonInfos)
            {
               if(_loc12_ != null && _loc12_.getDragonId() == param1.executePetDragonIds[0])
               {
                  _loc8_ = _loc12_.isGlittery() ? int(_loc7_.lightedSkillId) : int(_loc7_.skillId);
                  _loc11_ = true;
                  break;
               }
            }
            if(!_loc11_)
            {
               return;
            }
         }
         var _loc9_:SkillDefine = param3.getSkillDefineById(_loc8_);
         if(_loc9_ != null)
         {
            BattleActionCacheSupport.addAction(_loc7_.actionResId,_loc9_.actionFrame,param1.sourceTeamId == 1,true,param6,param5);
         }
      }
      
      private static function addAction(param1:int, param2:int, param3:Boolean, param4:Boolean, param5:Boolean, param6:Object) : void
      {
         var _loc8_:Object = null;
         var _loc9_:Object = null;
         if(param2 <= 0)
         {
            return;
         }
         var _loc7_:Array = param6.framesByFace[param1] as Array;
         if(_loc7_ == null)
         {
            _loc7_ = [];
            param6.framesByFace[param1] = _loc7_;
         }
         if(_loc7_.indexOf(param2) == -1)
         {
            _loc7_.push(param2);
         }
         if(param4)
         {
            _loc8_ = param6.backgroundsByFace[param1];
            if(_loc8_ == null)
            {
               _loc8_ = {};
               param6.backgroundsByFace[param1] = _loc8_;
            }
            _loc9_ = _loc8_[param2];
            if(_loc9_ == null)
            {
               _loc9_ = {
                  "directions":0,
                  "target":false
               };
               _loc8_[param2] = _loc9_;
            }
            _loc9_.directions |= param3 ? 2 : 1;
            _loc9_.target = _loc9_.target || param5;
         }
      }
      
      public function tryCacheActions(param1:Function) : void
      {
         var domain:ApplicationDomain;
         var plan:Object;
         var cachedClasses:Object;
         var cacheLevel:int = 0;
         var value:* = undefined;
         var commonEffects:Array = null;
         var effectClassName:String = null;
         var self:BattleActionCacheSupport = null;
         var cacheFrame:int = 0;
         var file:String = null;
         var actionId:String = null;
         var className:String = null;
         var frames:Array = null;
         var extraFrames:Array = null;
         var extraFrame:int = 0;
         var actionClass:Class = null;
         var frame:int = 0;
         var action:MovieClip = null;
         var movie:MovieClip = null;
         var effectClass:Class = null;
         var effect:MovieClip = null;
         var callback:Function = param1;
         if(this._actionCacheContainer != null)
         {
            return;
         }
         this._callback = callback;
         cacheLevel = BattleBridge.getCacheActionMode();
         if(cacheLevel == BattleBridge.CACHE_ACTION_MODE_NOTHING)
         {
            this.completeActionCache();
            return;
         }
         domain = BattleContentUtil.getContentProperty(this._content,BattleContentUtil.PN_DOMAIN);
         plan = {
            "framesByFace":{},
            "backgroundsByFace":{}
         };
         if(cacheLevel >= BattleBridge.CACHE_ACTION_MODE_LEVEL_2)
         {
            try
            {
               plan = BattleActionCacheSupport.collect(this._content);
            }
            catch(error:Error)
            {
            }
         }
         cachedClasses = {};
         this._actionCacheContainer = new Sprite();
         this._actionCacheContainer.x = -10000;
         this._actionCacheContainer.y = -10000;
         this._actionCacheContainer.mouseEnabled = false;
         this._actionCacheContainer.mouseChildren = false;
         for each(value in this._downloadList)
         {
            file = value as String;
            if(!(file == null || file.indexOf(BattleActionCacheSupport.ACTION_FILE_PREFIX) != 0))
            {
               actionId = file.substr(BattleActionCacheSupport.ACTION_FILE_PREFIX.length);
               className = "mmo.battle.action.Action" + actionId;
               if(!domain.hasDefinition(className))
               {
                  className = "mmo.battle.action.ActionDefault";
               }
               if(domain.hasDefinition(className))
               {
                  frames = cachedClasses[className] as Array;
                  if(frames == null)
                  {
                     frames = BattleActionCacheSupport.CACHE_ACTION_FRAMES.concat();
                     cachedClasses[className] = frames;
                  }
                  extraFrames = SpineLoader.checkHasSpineCache(file) ? null : plan.framesByFace[actionId] as Array;
                  for each(extraFrame in extraFrames)
                  {
                     if(frames.indexOf(extraFrame) == -1)
                     {
                        frames.push(extraFrame);
                     }
                  }
               }
            }
         }
         for(className in cachedClasses)
         {
            actionClass = domain.getDefinition(className) as Class;
            for each(frame in cachedClasses[className])
            {
               action = new actionClass() as MovieClip;
               if(frame < 1 || frame > action.totalFrames)
               {
                  DisplayUtil.stop(action);
               }
               else
               {
                  action.gotoAndStop(frame);
                  movie = action.getChildByName("mc") as MovieClip;
                  if(movie == null && action.numChildren > 0)
                  {
                     movie = action.getChildAt(0) as MovieClip;
                  }
                  if(movie == null)
                  {
                     DisplayUtil.stop(action);
                  }
                  else
                  {
                     this.addActionCacheMovie(movie,cacheLevel);
                     DisplayUtil.stop(action);
                  }
               }
            }
         }
         commonEffects = [];
         for each(effectClassName in BattleActionCacheSupport.CACHE_COMMON_EFFECT_CLASSES)
         {
            if(domain.hasDefinition(effectClassName))
            {
               effectClass = domain.getDefinition(effectClassName) as Class;
               effect = new effectClass() as MovieClip;
               if(effect != null)
               {
                  commonEffects.push(effect);
                  this.addActionCacheMovie(effect,BattleBridge.CACHE_ACTION_MODE_LEVEL_2);
               }
            }
         }
         if(cacheLevel >= BattleBridge.CACHE_ACTION_MODE_LEVEL_3)
         {
            this.cacheActionBackgrounds(domain,plan.backgroundsByFace,cacheLevel);
         }
         if(this._actionCacheContainer.numChildren == 0)
         {
            this.completeActionCache();
            return;
         }
         self = this;
         cacheFrame = 1;
         this._actionCacheFrameListener = function(param1:Event):void
         {
            var _loc3_:MovieClip = null;
            var _loc2_:* = int(self._actionCacheContainer.numChildren - 1);
            while(_loc2_ >= 0)
            {
               _loc3_ = self._actionCacheContainer.getChildAt(_loc2_) as MovieClip;
               if(cacheLevel >= BattleBridge.CACHE_ACTION_MODE_LEVEL_2 || commonEffects.indexOf(_loc3_) != -1)
               {
                  if(cacheFrame > _loc3_.totalFrames)
                  {
                     self.removeActionCacheMovie(_loc3_);
                  }
                  else
                  {
                     _loc3_.gotoAndStop(cacheFrame);
                  }
               }
               else if(_loc3_.currentFrame == _loc3_.totalFrames)
               {
                  self.removeActionCacheMovie(_loc3_);
               }
               _loc2_--;
            }
            ++cacheFrame;
            if(self._actionCacheContainer.numChildren == 0)
            {
               self.completeActionCache();
            }
         };
         this._actionCacheContainer.addEventListener(Event.ENTER_FRAME,this._actionCacheFrameListener);
         LoaderContainer.instance.stage.addChild(this._actionCacheContainer);
      }
      
      private function cacheActionBackgrounds(param1:ApplicationDomain, param2:Object, param3:int) : void
      {
         var _loc5_:String = null;
         var _loc6_:String = null;
         var _loc7_:Object = null;
         var _loc4_:Object = {};
         for(_loc5_ in param2)
         {
            for(_loc6_ in param2[_loc5_])
            {
               _loc7_ = param2[_loc5_][_loc6_];
               if(_loc7_.target)
               {
                  this.cacheActionBackground(param1,"mmo.battle.action.Action_Target_Background" + _loc5_ + "_" + _loc6_,"",_loc7_.directions,_loc4_,param3);
               }
               this.cacheActionBackground(param1,"mmo.battle.action.Action_FullScreen_Background" + _loc5_ + "_" + _loc6_,"battleaction/fullscreen/background" + _loc5_ + "_" + _loc6_,_loc7_.directions,_loc4_,param3);
               this.cacheActionBackground(param1,"mmo.battle.action.Action_FullScreen_Foreground" + _loc5_ + "_" + _loc6_,"battleaction/fullscreen/foreground" + _loc5_ + "_" + _loc6_,_loc7_.directions,_loc4_,param3);
            }
         }
      }
      
      private function cacheActionBackground(param1:ApplicationDomain, param2:String, param3:String, param4:int, param5:Object, param6:int) : void
      {
         var _loc7_:int = 0;
         var _loc8_:SkeletonMovieClip = null;
         var _loc9_:String = null;
         var _loc10_:String = null;
         var _loc11_:Class = null;
         if(param3.length > 0 && Boolean(SpineLoader.checkHasSpineCache(param3)))
         {
            _loc7_ = 1;
            while(_loc7_ <= 2)
            {
               if((param4 & _loc7_) != 0)
               {
                  _loc8_ = SpineLoader.create(param3);
                  _loc9_ = _loc7_ == 2 && _loc8_.animationNum > 1 ? "2" : "1";
                  _loc10_ = param2 + "_" + _loc9_;
                  if(param5[_loc10_])
                  {
                     _loc8_.dispose();
                  }
                  else
                  {
                     param5[_loc10_] = true;
                     _loc8_.setAnimation(_loc9_);
                     this.addActionCacheMovie(_loc8_,param6);
                  }
               }
               _loc7_++;
            }
         }
         else if(!param5[param2] && param1.hasDefinition(param2))
         {
            param5[param2] = true;
            _loc11_ = param1.getDefinition(param2) as Class;
            this.addActionCacheMovie(new _loc11_() as MovieClip,param6);
         }
      }
      
      private function addActionCacheMovie(param1:MovieClip, param2:int) : void
      {
         param1.cacheAsBitmap = true;
         this._actionCacheContainer.addChild(param1);
         if(param2 >= BattleBridge.CACHE_ACTION_MODE_LEVEL_2)
         {
            param1.gotoAndStop(1);
         }
         else
         {
            param1.gotoAndPlay(1);
         }
      }
      
      private function removeActionCacheMovie(param1:MovieClip) : void
      {
         DisplayUtil.stopAndRemove(param1);
         if(param1 is SkeletonMovieClip)
         {
            (param1 as SkeletonMovieClip).dispose();
         }
      }
      
      private function clearActionCache() : void
      {
         if(this._actionCacheContainer != null)
         {
            this._actionCacheContainer.removeEventListener(Event.ENTER_FRAME,this._actionCacheFrameListener);
            while(this._actionCacheContainer.numChildren > 0)
            {
               this.removeActionCacheMovie(this._actionCacheContainer.getChildAt(0) as MovieClip);
            }
            DisplayUtil.stopAndRemove(this._actionCacheContainer);
            this._actionCacheContainer = null;
         }
         this._actionCacheFrameListener = null;
      }
      
      private function completeActionCache() : void
      {
         var _loc1_:Function = this._callback;
         this.cancel();
         if(_loc1_ != null)
         {
            _loc1_();
         }
      }
      
      public function cancel() : void
      {
         this._callback = null;
         this.clearActionCache();
         this._content = null;
         this._downloadList = null;
      }
   }
}

