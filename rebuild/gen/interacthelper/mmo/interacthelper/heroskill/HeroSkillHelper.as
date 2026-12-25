// LATER: decompiled from the live interact/interacthelper (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.interacthelper.heroskill
{
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import flash.text.TextField;
   import flash.utils.getDefinitionByName;
   import mmo.common.utils.tips.TipsManager;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.battleconfig.IBattleConfig;
   import mmo.interfaces.battleconfig.define.SkillDefine;
   import mmo.interfaces.formation.FormationPetInfo;
   import mmo.interfaces.formation.HeroSkillDefine;
   import mmo.interfaces.formation.IFormationService;
   import mmo.interfaces.pet.data.PetBriefInfo;
   import mmo.loader.scheduler.ResScheduler;
   
   public class HeroSkillHelper
   {
      
      private static const URL_RES:String = "interact/heroskill_res";
      
      private static const CLS_RES:String = "mmo.interacthelper.HeroSkill_res";
      
      private static var _formationSvc:IFormationService = ServiceContainer.getService(IFormationService);
      
      public function HeroSkillHelper()
      {
         super();
      }
      
      public static function addHeroSkillById(param1:Sprite, param2:int, param3:Number = 0, param4:int = 0, param5:Boolean = true, param6:Sprite = null, param7:Boolean = true, param8:Array = null, param9:Function = null) : void
      {
         var battleConfig:IBattleConfig = null;
         var container:Sprite = param1;
         var heroSkillId:int = param2;
         var x:Number = param3;
         var y:int = param4;
         var addSkillTips:Boolean = param5;
         var mcHeroSkill:Sprite = param6;
         var useConfiguredColor:Boolean = param7;
         var petList:Array = param8;
         var attributeFunc:Function = param9;
         var addIcon:Function = function(param1:Sprite):void
         {
            var _loc4_:Sprite = null;
            var _loc5_:MovieClip = null;
            var _loc6_:MovieClip = null;
            var _loc7_:TextField = null;
            var _loc8_:IFormationService = null;
            var _loc9_:HeroSkillDefine = null;
            var _loc10_:SkillDefine = null;
            var _loc11_:TextField = null;
            if(container != null)
            {
               param1.x = x;
               param1.y = y;
               container.addChild(param1);
            }
            var _loc2_:Sprite = param1["noHSkill"];
            var _loc3_:Sprite = param1["hSkill"];
            if(heroSkillId > 0)
            {
               _loc2_.visible = false;
               _loc3_.visible = true;
               _loc4_ = _loc3_["mcName"];
               _loc5_ = _loc3_["mcType"];
               _loc6_ = _loc4_["icon"];
               _loc7_ = _loc4_["txtName"];
               _loc8_ = ServiceContainer.getService(IFormationService);
               _loc9_ = _loc8_.getHeroSkillDefinesById(heroSkillId)[0];
               if(_loc9_ == null)
               {
                  throw new Error("Can not find heroSkillDefine, id: " + heroSkillId);
               }
               if(_loc5_ != null)
               {
                  _loc5_.gotoAndStop(_loc9_.isSuper() ? 2 : 1);
               }
               _loc6_.visible = _formationSvc.isHeroSkillDefineEffectForm(_loc9_,petList || []);
               _loc6_.gotoAndStop(_loc9_.type);
               _loc10_ = battleConfig.getSkillDefineById(heroSkillId);
               _loc7_.text = _loc10_.name;
               _loc11_ = _loc3_.getChildByName("txtAttribute") as TextField;
               if(_loc11_ != null)
               {
                  _loc11_.htmlText = _loc10_.description;
                  if(!useConfiguredColor)
                  {
                     _loc11_.textColor = _loc11_.textColor;
                  }
               }
               if(addSkillTips)
               {
                  TipsManager.getInstance().addComplexTips(_loc4_,_loc10_.name,_formationSvc.getHeroSkillTips(heroSkillId,battleConfig,petList,attributeFunc));
               }
            }
            else
            {
               _loc2_.visible = true;
               _loc3_.visible = false;
            }
         };
         ServiceContainer.tryGetService(IBattleConfig,function(param1:IBattleConfig, param2:Object):void
         {
            var cls:Class = null;
            var icon:Sprite = null;
            var service:IBattleConfig = param1;
            var params:Object = param2;
            battleConfig = service;
            if(mcHeroSkill != null)
            {
               addIcon(mcHeroSkill);
            }
            else if(ApplicationDomain.currentDomain.hasDefinition(CLS_RES))
            {
               cls = getDefinitionByName(CLS_RES) as Class;
               icon = new cls() as Sprite;
               addIcon(icon);
            }
            else
            {
               ResScheduler.getResource(URL_RES,function(param1:Sprite):void
               {
                  addIcon(param1);
               },CLS_RES);
            }
         });
      }
      
      public static function setHeroSkillById(param1:Sprite, param2:int, param3:Array = null, param4:Function = null) : void
      {
         var battleConfig:IBattleConfig = null;
         var container:Sprite = param1;
         var heroSkillId:int = param2;
         var petList:Array = param3;
         var attributeFunc:Function = param4;
         ServiceContainer.tryGetService(IBattleConfig,function(param1:IBattleConfig, param2:Object):void
         {
            var _loc5_:Sprite = null;
            var _loc6_:MovieClip = null;
            var _loc7_:MovieClip = null;
            var _loc8_:TextField = null;
            var _loc9_:IFormationService = null;
            var _loc10_:HeroSkillDefine = null;
            var _loc11_:SkillDefine = null;
            var _loc12_:TextField = null;
            battleConfig = param1;
            var _loc3_:Sprite = container["noHSkill"];
            var _loc4_:Sprite = container["hSkill"];
            if(heroSkillId > 0)
            {
               _loc3_.visible = false;
               _loc4_.visible = true;
               _loc5_ = _loc4_["mcName"];
               _loc6_ = _loc4_["mcType"];
               _loc7_ = _loc5_["icon"];
               _loc8_ = _loc5_["txtName"];
               _loc9_ = ServiceContainer.getService(IFormationService);
               _loc10_ = _loc9_.getHeroSkillDefinesById(heroSkillId)[0];
               _loc7_.visible = _formationSvc.isHeroSkillDefineEffectForm(_loc10_,petList || []);
               if(_loc6_ != null)
               {
                  _loc6_.gotoAndStop(_loc10_.isSuper() ? 2 : 1);
               }
               _loc7_.gotoAndStop(_loc10_.type);
               _loc11_ = battleConfig.getSkillDefineById(heroSkillId);
               _loc8_.text = _loc11_.name;
               _loc12_ = _loc4_.getChildByName("txtAttribute") as TextField;
               if(_loc12_ != null)
               {
                  _loc12_.htmlText = _loc11_.description;
               }
               TipsManager.getInstance().removeTips(_loc5_);
               TipsManager.getInstance().addComplexTips(_loc5_,_loc11_.name,_formationSvc.getHeroSkillTips(heroSkillId,battleConfig,petList,attributeFunc));
            }
            else
            {
               _loc3_.visible = true;
               _loc4_.visible = false;
            }
         });
      }
      
      public static function addHeroSkillByFormation(param1:Sprite, param2:String, param3:Array, param4:Number = 0, param5:int = 0, param6:Boolean = true, param7:Sprite = null, param8:Boolean = true) : void
      {
         addHeroSkillById(param1,getDefaultHeroSkillId(param2,param3),param4,param5,param6,param7,param8);
      }
      
      public static function getDefaultHeroSkillId(param1:String, param2:Array) : int
      {
         var _loc3_:IFormationService = ServiceContainer.getService(IFormationService);
         return _loc3_.getDefaultHeroSkillId(param1,param2);
      }
      
      public static function getDefaultPsychicsSkillId(param1:String, param2:Array) : int
      {
         var _loc3_:IFormationService = ServiceContainer.getService(IFormationService);
         return _loc3_.getDefaultPsychicsSkillId(param1,param2);
      }
      
      private static function getRaceIdById(param1:int, param2:Array, param3:Boolean = false) : int
      {
         var _loc5_:Object = null;
         var _loc4_:int = 0;
         while(_loc4_ < param2.length)
         {
            if(param1 == param2[_loc4_].id)
            {
               if(!param3)
               {
                  return getRaceIdInObject(param2[_loc4_]);
               }
               _loc5_ = param2[_loc4_];
               if(getSummonerIdInObject(_loc5_) <= 0)
               {
                  return getRaceIdInObject(_loc5_);
               }
            }
            _loc4_++;
         }
         return 0;
      }
      
      private static function getRaceIdInObject(param1:Object) : int
      {
         if(param1 is FormationPetInfo)
         {
            return FormationPetInfo(param1).faceId;
         }
         if(param1 is PetBriefInfo)
         {
            return PetBriefInfo(param1).faceId;
         }
         return param1.fr;
      }
      
      private static function getSummonerIdInObject(param1:Object) : int
      {
         if(param1 is FormationPetInfo)
         {
            return FormationPetInfo(param1).summonerId;
         }
         if(param1 is PetBriefInfo)
         {
            return PetBriefInfo(param1).summonerId;
         }
         return param1.srpi;
      }
   }
}

