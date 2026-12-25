// LATER: decompiled from the live interact/interacthelper (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.interacthelper.skillicon
{
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import flash.text.TextField;
   import flash.utils.getDefinitionByName;
   import mmo.common.DisplayUtil;
   import mmo.common.ProgressFullSprite;
   import mmo.common.utils.tips.TipsManager;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.battleconfig.IBattleConfig;
   import mmo.interfaces.battleconfig.consts.SkillTypes;
   import mmo.interfaces.battleconfig.define.SkillDefine;
   import mmo.interfaces.interacthelper.SkillIconGroupTypes;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   import mmo.loader.scheduler.ResScheduler;
   
   public class SkillIconHelper
   {
      
      private static const URL_INTERACT_HELPER_SKILL_ICON_RES:String = "interact/skillicon_res";
      
      private static const CLS_SKILL_ICON_RES:String = "mmo.interacthelper.skillIcon.Skill_res";
      
      public function SkillIconHelper()
      {
         super();
      }
      
      public static function addGroupSkillIcon(param1:Sprite, param2:int, param3:Array, param4:Array, param5:Number = 0, param6:int = 0, param7:Number = 60, param8:Boolean = true) : void
      {
         var _loc10_:int = 0;
         var _loc9_:int = 0;
         while(_loc9_ < param3.length)
         {
            if(_loc9_ >= 1)
            {
               _loc10_ = int(param4[_loc9_ - 1]);
            }
            else
            {
               _loc10_ = 0;
            }
            addSkillIcon(param1,param2,param3[_loc9_],param5,param6,param7,param8,_loc10_);
            _loc9_++;
         }
      }
      
      public static function addSkillIcon(param1:Sprite, param2:int, param3:int = 0, param4:Number = 0, param5:int = 0, param6:Number = 60, param7:Boolean = true, param8:int = 10) : void
      {
         var addIcon:Function;
         var petDictionaryData:IPetDictionaryDataService;
         var dataItem:PetDictionaryDataItem;
         var clsName:String = null;
         var cls:Class = null;
         var icon:Sprite = null;
         var container:Sprite = param1;
         var raceId:int = param2;
         var skillIconType:int = param3;
         var x:Number = param4;
         var y:int = param5;
         var height:Number = param6;
         var addSkillTips:Boolean = param7;
         var iconGap:int = param8;
         if(container == null)
         {
            throw new Error("container is null");
         }
         addIcon = function(param1:Sprite):void
         {
            var _loc4_:Sprite = null;
            if(container == null)
            {
               return;
            }
            var _loc2_:int = x;
            var _loc3_:int = 0;
            while(_loc3_ < container.numChildren)
            {
               _loc4_ = container.getChildAt(_loc3_) as Sprite;
               _loc2_ = _loc2_ + _loc4_.width + iconGap;
               _loc3_++;
            }
            param1.x = _loc2_;
            param1.y = y;
            param1.name = "type" + skillIconType;
            if(skillIconType == SkillIconGroupTypes.HERO_SKILL_ICON_TYPE)
            {
               container.addChildAt(param1,0);
            }
            else
            {
               container.addChild(param1);
            }
            DisplayUtil.scaleDisplay(param1,0,height);
            if(skillIconType == SkillIconGroupTypes.NORMAL_SKILL_ICON_TYPE)
            {
               setNormalSkillInfo(param1,raceId,addSkillTips);
            }
            else if(skillIconType == SkillIconGroupTypes.UNIQUE_SKILL_ICON_TYPE)
            {
               setUniqueSkillInfo(param1,raceId,addSkillTips);
            }
            else if(skillIconType == SkillIconGroupTypes.HERO_SKILL_ICON_TYPE)
            {
               setHeroSkillInfo(param1,raceId,addSkillTips);
            }
         };
         petDictionaryData = ServiceContainer.getService(IPetDictionaryDataService);
         dataItem = petDictionaryData.getDataItemByRaceId(raceId);
         if(dataItem.heroSkillNo == 0 && skillIconType == SkillIconGroupTypes.HERO_SKILL_ICON_TYPE)
         {
            return;
         }
         clsName = CLS_SKILL_ICON_RES + skillIconType;
         if(ApplicationDomain.currentDomain.hasDefinition(clsName))
         {
            cls = getDefinitionByName(clsName) as Class;
            icon = new cls() as Sprite;
            addIcon(icon);
         }
         else
         {
            ResScheduler.getResource(URL_INTERACT_HELPER_SKILL_ICON_RES,function(param1:Sprite):void
            {
               addIcon(param1);
            },clsName);
         }
      }
      
      private static function setNormalSkillInfo(param1:Sprite, param2:int, param3:Boolean) : void
      {
         var txtNormalSkillName:TextField = null;
         var spNormalSkillSign:Sprite = null;
         var mcNormalSkillType:MovieClip = null;
         var icon:Sprite = param1;
         var raceId:int = param2;
         var addSkillTips:Boolean = param3;
         txtNormalSkillName = icon["nsname"] as TextField;
         spNormalSkillSign = icon["nssign"] as Sprite;
         mcNormalSkillType = icon["nstype"] as MovieClip;
         ProgressFullSprite.show(false);
         ServiceContainer.tryGetService(IBattleConfig,function(param1:IBattleConfig, param2:Object):void
         {
            ProgressFullSprite.close();
            var _loc3_:IPetDictionaryDataService = ServiceContainer.getService(IPetDictionaryDataService);
            var _loc4_:PetDictionaryDataItem = _loc3_.getDataItemByRaceId(raceId);
            var _loc5_:SkillDefine = param1.getSkillDefineById(_loc4_.norSkillNo);
            if(isMagicSkill(_loc5_))
            {
               mcNormalSkillType.gotoAndStop(_loc4_.isGodJob() ? 3 : 1);
            }
            else
            {
               mcNormalSkillType.gotoAndStop(_loc4_.isGodJob() ? 4 : 2);
            }
            txtNormalSkillName.text = _loc5_.name;
            spNormalSkillSign.visible = _loc5_.isBossSkill;
            if(addSkillTips)
            {
               TipsManager.getInstance().addComplexTips(icon,_loc5_.name,_loc5_.description);
            }
         });
      }
      
      private static function isMagicSkill(param1:SkillDefine) : Boolean
      {
         return param1.type2 == SkillTypes.MAGIC || param1.type2 == SkillTypes.SUPER_MAGIC;
      }
      
      private static function setUniqueSkillInfo(param1:Sprite, param2:int, param3:Boolean) : void
      {
         var txtUniqueSkillName:TextField = null;
         var spUniqueSkillSign:Sprite = null;
         var mcUniqueSkillType:MovieClip = null;
         var icon:Sprite = param1;
         var raceId:int = param2;
         var addSkillTips:Boolean = param3;
         txtUniqueSkillName = icon["usname"] as TextField;
         spUniqueSkillSign = icon["ussign"] as Sprite;
         mcUniqueSkillType = icon["ustype"] as MovieClip;
         ProgressFullSprite.show(false);
         ServiceContainer.tryGetService(IBattleConfig,function(param1:IBattleConfig, param2:Object):void
         {
            var _loc6_:SkillDefine = null;
            var _loc9_:int = 0;
            ProgressFullSprite.close();
            var _loc3_:IPetDictionaryDataService = ServiceContainer.getService(IPetDictionaryDataService);
            var _loc4_:PetDictionaryDataItem = _loc3_.getDataItemByRaceId(raceId);
            var _loc5_:SkillDefine = param1.getSkillDefineById(_loc4_.norSkillNo);
            var _loc7_:int = 1;
            var _loc8_:Boolean = isMagicSkill(_loc5_);
            if(_loc4_.isGodJob())
            {
               _loc9_ = 0;
               if(_loc4_.ultSkillNo > 0)
               {
                  _loc9_ = int(_loc4_.ultSkillNo);
                  _loc7_ = _loc8_ ? 2 : 3;
               }
               else
               {
                  _loc9_ = int(_loc4_.ultSuperSkillNo);
                  _loc7_ = _loc8_ ? 4 : 5;
               }
               _loc6_ = param1.getSkillDefineById(_loc9_);
            }
            else
            {
               _loc6_ = param1.getSkillDefineById(_loc4_.ultSkillNo);
            }
            mcUniqueSkillType.gotoAndStop(_loc7_);
            spUniqueSkillSign.visible = _loc6_.isBossSkill;
            txtUniqueSkillName.text = _loc6_.name;
            if(addSkillTips)
            {
               TipsManager.getInstance().addComplexTips(icon,_loc6_.name,_loc6_.description);
            }
         });
      }
      
      private static function setHeroSkillInfo(param1:Sprite, param2:int, param3:Boolean) : void
      {
         var txtHsName:TextField = null;
         var icon:Sprite = param1;
         var raceId:int = param2;
         var addSkillTips:Boolean = param3;
         txtHsName = icon["hsname"] as TextField;
         ProgressFullSprite.show(false);
         ServiceContainer.tryGetService(IBattleConfig,function(param1:IBattleConfig, param2:Object):void
         {
            ProgressFullSprite.close();
            var _loc3_:IPetDictionaryDataService = ServiceContainer.getService(IPetDictionaryDataService);
            var _loc4_:PetDictionaryDataItem = _loc3_.getDataItemByRaceId(raceId);
            var _loc5_:SkillDefine = param1.getSkillDefineById(_loc4_.heroSkillNo);
            txtHsName.text = _loc5_.name;
            if(addSkillTips)
            {
               TipsManager.getInstance().addComplexTips(icon,_loc5_.name,_loc5_.description);
            }
         });
      }
   }
}

