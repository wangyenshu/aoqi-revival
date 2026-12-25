// LATER: decompiled from the live interact/interacthelper (the 2014 copy is lost), written by tools/gen_module.py.
// REVIVAL: patched (tools/data/module-patches.json): the later module preloads the skill-icon art with no callback (null), which the later loader passes over; the 2014 loader (loader.swf?20140930) calls every callback it is given, and threw a TypeError at every boot (ResScheduler/onLoadComplete): it is given one that does nothing.
package mmo.interacthelper.skillicon
{
   import com.adobe.utils.StringUtil;
   import flash.display.DisplayObjectContainer;
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   import flash.system.ApplicationDomain;
   import flash.text.TextField;
   import flash.utils.ByteArray;
   import flash.utils.getDefinitionByName;
   import mmo.common.DisplayUtil;
   import mmo.common.InstanceUtil;
   import mmo.common.ProgressFullSprite;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.common.utils.tips.TipsManager;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.battleconfig.IBattleConfig;
   import mmo.interfaces.battleconfig.consts.SkillTypes;
   import mmo.interfaces.battleconfig.define.SkillDefine;
   import mmo.interfaces.battleconfig.define.SummonDefine;
   import mmo.interfaces.formation.IFormationService;
   import mmo.interfaces.formation.PsychicsSkillDefine;
   import mmo.interfaces.interacthelper.IInteractHelper;
   import mmo.interfaces.interacthelper.NewSkillIconInfo;
   import mmo.interfaces.pet.data.IPetDataService;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.interfaces.pet.data.PetBriefInfo;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   import mmo.interfaces.pet.peticon.IPetIcon;
   import mmo.interfaces.pet.peticon.PetIconContainer;
   import mmo.interfaces.pet.peticon.PetIconType;
   import mmo.interfaces.summon.ISummonService;
   import mmo.loader.common.datastructures.HashMap;
   import mmo.loader.scheduler.ResPriority;
   import mmo.loader.scheduler.ResScheduler;
   import mmo.region.Translator;
   
   public class NewSkillIconHelper
   {
      
      private static var _tipsPanel:Sprite;
      
      private static var _sourcePanel:Sprite;
      
      private static var _container:DisplayObjectContainer;
      
      private static const ICON_POINT:Point = new Point(-158.8,1.65);
      
      private static const ICON_POINT_WITHOUT_TEXT:Point = new Point(-193.8,30.55);
      
      private static const ICON_HERO_POINT:Point = new Point(-187.8,28.55);
      
      private static const ICON_CALL_POINT:Point = new Point(-187.8,28.55);
      
      private static const ICON_LARGE_POINT:Point = new Point(-187.8,28.55);
      
      private static const ICON_DRAGON_POINT:Point = new Point(-187.8,28.55);
      
      private static const ICON_YUANLI_POINT:Point = new Point(-187.8,28.55);
      
      private static const ICON_PSYCHICS_POINT:Point = new Point(-187.8,28.55);
      
      private static var _summonMap:HashMap = new HashMap();
      
      private static var _domain:ApplicationDomain = ApplicationDomain.currentDomain;
      
      private static const DEFAULT_SKILL_TAG_FRAME:int = -1;
      
      private static const SKILL_TAG_FRAME_PHY:int = 1;
      
      private static const SKILL_TAG_FRAME_MAG:int = 2;
      
      private static const SKILL_TAG_FRAME_ULT:int = 3;
      
      private static const SKILL_TAG_FRAME_SPHY:int = 4;
      
      private static const SKILL_TAG_FRAME_SMAG:int = 5;
      
      public function NewSkillIconHelper()
      {
         super();
      }
      
      public static function addSkillIcon(param1:Sprite, param2:int, param3:Boolean = false, param4:int = -1, param5:int = -1, param6:IBattleConfig = null, param7:Sprite = null, param8:NewSkillIconInfo = null, param9:Boolean = true, param10:PetBriefInfo = null, param11:Boolean = true, param12:Boolean = false, param13:Boolean = false, param14:Boolean = false, param15:int = -1, param16:Boolean = false) : void
      {
         var container:Sprite = param1;
         var raceId:int = param2;
         var isShowSummonPanel:Boolean = param3;
         var petId:int = param4;
         var summonedPetRaceId:int = param5;
         var battleConfig:IBattleConfig = param6;
         var mcIcon:Sprite = param7;
         var newSkillIconInfo:NewSkillIconInfo = param8;
         var addSkillTips:Boolean = param9;
         var petBriefInfo:PetBriefInfo = param10;
         var addPsychisSkillTip:Boolean = param11;
         var mini:Boolean = param12;
         var multilFormTip:Boolean = param13;
         var isShowCarryPanel:Boolean = param14;
         var carriedPetRaceId:int = param15;
         var innerTipsAvailable:Boolean = param16;
         if(raceId == -1)
         {
            return;
         }
         if(battleConfig == null)
         {
            ServiceContainer.tryGetService(IBattleConfig,function(param1:IBattleConfig, param2:Object):void
            {
               addSkillIconWithBattleConfig(container,raceId,isShowSummonPanel,petId,summonedPetRaceId,param1,mcIcon,newSkillIconInfo,addSkillTips,petBriefInfo,addPsychisSkillTip,mini,multilFormTip,isShowCarryPanel,carriedPetRaceId,innerTipsAvailable);
            });
         }
         else
         {
            addSkillIconWithBattleConfig(container,raceId,isShowSummonPanel,petId,summonedPetRaceId,battleConfig,mcIcon,newSkillIconInfo,addSkillTips,petBriefInfo,addPsychisSkillTip,mini,multilFormTip,isShowCarryPanel,carriedPetRaceId,innerTipsAvailable);
         }
      }
      
      public static function setSkillIconLocation(param1:Sprite, param2:int, param3:NewSkillIconInfo = null) : void
      {
         var _loc23_:Boolean = false;
         var _loc24_:Boolean = false;
         if(param3 == null)
         {
            param3 = new NewSkillIconInfo(ICON_POINT.x,ICON_POINT.y,ICON_HERO_POINT.x,ICON_HERO_POINT.y,ICON_CALL_POINT.x,ICON_CALL_POINT.y,ICON_LARGE_POINT.x,ICON_LARGE_POINT.y,ICON_DRAGON_POINT.x,ICON_DRAGON_POINT.y,ICON_YUANLI_POINT.x,ICON_YUANLI_POINT.y,ICON_PSYCHICS_POINT.x,ICON_PSYCHICS_POINT.y);
         }
         var _loc4_:IPetDictionaryDataService = ServiceContainer.getService(IPetDictionaryDataService);
         var _loc5_:PetDictionaryDataItem = _loc4_.getDataItemByRaceId(param2);
         var _loc6_:Sprite = param1.getChildByName("hsicon") as Sprite;
         var _loc7_:TextField = _loc6_.getChildByName("hsname") as TextField;
         var _loc8_:Sprite = param1.getChildByName("nsicon") as Sprite;
         var _loc9_:TextField = _loc8_.getChildByName("nsname") as TextField;
         var _loc10_:Sprite = _loc8_.getChildByName("nssign") as Sprite;
         var _loc11_:MovieClip = _loc8_.getChildByName("nstype") as MovieClip;
         var _loc12_:Sprite = param1.getChildByName("usicon") as Sprite;
         var _loc13_:TextField = _loc12_.getChildByName("usname") as TextField;
         var _loc14_:Sprite = _loc12_.getChildByName("ussign") as Sprite;
         var _loc15_:Sprite = param1["msicon"];
         var _loc16_:Sprite = param1["lsicon"];
         var _loc17_:TextField = _loc16_.getChildByName("lsname") as TextField;
         var _loc18_:Sprite = param1["dsicon"];
         var _loc19_:TextField = _loc18_.getChildByName("dsname") as TextField;
         var _loc20_:Sprite = param1.getChildByName("pcsicon") as Sprite;
         var _loc21_:TextField = _loc20_.getChildByName("pcsname") as TextField;
         _loc18_.visible = false;
         _loc16_.visible = false;
         _loc15_.visible = false;
         _loc6_.visible = false;
         _loc20_.visible = false;
         var _loc22_:int = 1;
         if(_loc5_ != null)
         {
            _loc23_ = _loc5_.heroSkillNo > 0 ? true : false;
            _loc24_ = _loc5_.psychicsSkillNo > 0;
            if(_loc22_ != -1)
            {
               _loc15_.visible = true;
               _loc8_.x = param3.spNormalSkillIcon_CallX;
               _loc12_.x = param3.spUniqueSkillIcon_CallX;
            }
            else if(_loc23_)
            {
               _loc6_.visible = true;
               _loc8_.x = param3.spNormalSkillIcon_HeroX;
               _loc12_.x = param3.spUniqueSkillIcon_HeroX;
            }
            else if(_loc5_.isLargePet())
            {
               _loc16_.visible = true;
               _loc8_.x = param3.spNormalSkillIcon_LargeX;
               _loc12_.x = param3.spUniqueSkillIcon_LargeX;
            }
            else if(_loc5_.isDragonJob())
            {
               _loc18_.visible = true;
               _loc8_.x = param3.spNormalSkillIcon_DragonX;
               _loc8_.y = param3.spUniqueSkillIcon_DragonX;
            }
            else if(_loc24_)
            {
               _loc20_.visible = true;
               _loc8_.x = param3.spNormalSkillIcon_PsychicsX;
               _loc12_.x = param3.spUniqueSkillIcon_PsychicsX;
            }
            else if(_loc9_ == null || _loc13_ == null)
            {
               _loc8_.x = ICON_POINT_WITHOUT_TEXT.x;
               _loc12_.x = ICON_POINT_WITHOUT_TEXT.y;
            }
            else
            {
               _loc8_.x = param3.spNormalSkillIcon_InitX;
               _loc12_.x = param3.spUniqueSkillIcon_InitX;
            }
         }
         if(_loc9_ == null)
         {
            _loc9_ = new TextField();
         }
         if(_loc13_ == null)
         {
            _loc13_ = new TextField();
         }
         _loc7_.text = "";
         _loc9_.text = "";
         _loc13_.text = "";
         _loc17_.text = "";
         _loc19_.text = "";
         _loc21_.text = "";
         _loc10_.visible = false;
         _loc14_.visible = false;
         _loc11_.gotoAndStop(2);
      }
      
      public static function preLoadRes() : void
      {
         ResScheduler.getResource("interact/newskillicon_res",function(content:*):void
         {
         },"",null,null,ResPriority.NORMAL,true,_domain);
      }
      
      private static function addSkillIconWithBattleConfig(param1:Sprite, param2:int, param3:Boolean, param4:int, param5:int, param6:IBattleConfig, param7:Sprite, param8:NewSkillIconInfo, param9:Boolean, param10:PetBriefInfo, param11:Boolean, param12:Boolean, param13:Boolean, param14:Boolean, param15:int, param16:Boolean = false) : void
      {
         var onResOk:Function = null;
         var cls:String = null;
         var container:Sprite = param1;
         var raceId:int = param2;
         var isShowSummonPanel:Boolean = param3;
         var petId:int = param4;
         var summonedPetRaceId:int = param5;
         var battleConfig:IBattleConfig = param6;
         var mcIcon:Sprite = param7;
         var newSkillIconInfo:NewSkillIconInfo = param8;
         var addSkillTips:Boolean = param9;
         var petBriefInfo:PetBriefInfo = param10;
         var addPsychisSkillTip:Boolean = param11;
         var mini:Boolean = param12;
         var multilFormTip:Boolean = param13;
         var isShowCarryPanel:Boolean = param14;
         var carriedPetRaceId:int = param15;
         var innerTipsAvailable:Boolean = param16;
         if(mcIcon == null)
         {
            onResOk = function(param1:Sprite):void
            {
               addSkillIconWithBattleConfigAndIcon(container,raceId,isShowSummonPanel,petId,summonedPetRaceId,battleConfig,param1["mcSkillIcon"],newSkillIconInfo,addSkillTips,false,petBriefInfo,addPsychisSkillTip,multilFormTip,isShowCarryPanel,carriedPetRaceId,innerTipsAvailable);
            };
            cls = "mmo.interacthelper.newskillIcon.Skill_res";
            if(mini)
            {
               cls += "_mini";
            }
            if(_domain.hasDefinition(cls))
            {
               onResOk(InstanceUtil.getInstance(cls,_domain));
            }
            else
            {
               ResScheduler.getResource("interact/newskillicon_res",onResOk,cls,null,null,ResPriority.NORMAL,true,_domain);
            }
         }
         else
         {
            addSkillIconWithBattleConfigAndIcon(container,raceId,isShowSummonPanel,petId,summonedPetRaceId,battleConfig,mcIcon,newSkillIconInfo,addSkillTips,true,petBriefInfo,addPsychisSkillTip,multilFormTip,isShowCarryPanel,carriedPetRaceId,innerTipsAvailable);
         }
      }
      
      private static function addSkillIconWithBattleConfigAndIcon(param1:Sprite, param2:int, param3:Boolean, param4:int, param5:int, param6:IBattleConfig, param7:Sprite, param8:NewSkillIconInfo, param9:Boolean, param10:Boolean, param11:PetBriefInfo, param12:Boolean, param13:Boolean, param14:Boolean, param15:int, param16:Boolean = false) : void
      {
         var spHeroSkillIcon:Sprite;
         var txtHeroSkillName:TextField;
         var spNormalSkillIcon:Sprite;
         var txtNormalSkillName:TextField;
         var spNormalSkillSign:Sprite;
         var mcNormalSkillType:MovieClip;
         var spUniqueSkillIcon:Sprite;
         var txtUniqueSkillName:TextField;
         var spUniqueSkillSign:Sprite;
         var mcUniqueSkillType:MovieClip;
         var spSummonIcon:Sprite;
         var mcSummon:MovieClip;
         var spLargeSkillIcon:Sprite;
         var txtLargeSkillName:TextField;
         var spDragonSkillIcon:Sprite;
         var txtDragonSkillName:TextField;
         var btnSummon:SimpleButton;
         var spYuanliSkillIcon:Sprite;
         var txtYuanliSkillName:TextField;
         var spYuanSkillNotOpen:Sprite;
         var spPsychicsSkillIcon:Sprite;
         var txtPsychicsSkillName:TextField;
         var dictionary:IPetDictionaryDataService;
         var data:PetDictionaryDataItem;
         var dragonJobSkillId:int;
         var largeSkillId:int;
         var heroSkillId:int;
         var psychicsSkillId:int;
         var normalSkillDefine:SkillDefine;
         var normalSkillTagFrame:int;
         var norByte:ByteArray;
         var uniqueSkillDefine:SkillDefine;
         var uniqueFrame:int;
         var uniqueSkillTagFrame:int;
         var isMagic:Boolean;
         var byte:ByteArray;
         var nowHasHeroSkill:Boolean = false;
         var nowHasYuanliSkill:Boolean = false;
         var nowHasPsychicsSkill:Boolean = false;
         var define:SummonDefine = null;
         var petIcon:Sprite = null;
         var petContainer:PetIconContainer = null;
         var petDataService:IPetDataService = null;
         var myPetInfo:PetBriefInfo = null;
         var yuanliSkillDefine:SkillDefine = null;
         var notOpenDescription:String = null;
         var openDescription:String = null;
         var dragonJobSkillDefine:SkillDefine = null;
         var largeSkillDefine:SkillDefine = null;
         var showLarge:MovieClip = null;
         var heroSkillDefine:SkillDefine = null;
         var psychicsSkillDefine:SkillDefine = null;
         var formationServcie:IFormationService = null;
         var psychicsSkillIdDefine:PsychicsSkillDefine = null;
         var calledPetRaceId:int = 0;
         var calletPetPddi:PetDictionaryDataItem = null;
         var calledPetInfoMc:MovieClip = null;
         var phsychicsTip:Sprite = null;
         var skillNo:int = 0;
         var container:Sprite = param1;
         var raceId:int = param2;
         var isShowSummonPanel:Boolean = param3;
         var petId:int = param4;
         var summonedPetRaceId:int = param5;
         var battleConfig:IBattleConfig = param6;
         var mcIcon:Sprite = param7;
         var newSkillIconInfo:NewSkillIconInfo = param8;
         var addSkillTips:Boolean = param9;
         var hasRes:Boolean = param10;
         var petBriefInfo:PetBriefInfo = param11;
         var addPsychisSkillTip:Boolean = param12;
         var multilFormTip:Boolean = param13;
         var isShowCarryPanel:Boolean = param14;
         var carriedPetRaceId:int = param15;
         var innerTipsAvailable:Boolean = param16;
         if(mcIcon.getChildByName("txtVersion") != null)
         {
            NewSkillIconHelperV2.addSkillIconWithBattleConfigAndIcon(container,raceId,isShowSummonPanel,petId,summonedPetRaceId,battleConfig,mcIcon,newSkillIconInfo,addSkillTips,hasRes,petBriefInfo,addPsychisSkillTip,multilFormTip,isShowCarryPanel,carriedPetRaceId,_domain,innerTipsAvailable);
            return;
         }
         spHeroSkillIcon = mcIcon["hsicon"];
         txtHeroSkillName = spHeroSkillIcon["hsname"];
         spNormalSkillIcon = mcIcon["nsicon"];
         txtNormalSkillName = spNormalSkillIcon["nsname"];
         spNormalSkillSign = spNormalSkillIcon["nssign"];
         mcNormalSkillType = spNormalSkillIcon["nstype"];
         spUniqueSkillIcon = mcIcon["usicon"];
         txtUniqueSkillName = spUniqueSkillIcon["usname"];
         spUniqueSkillSign = spUniqueSkillIcon["ussign"];
         mcUniqueSkillType = spUniqueSkillIcon["ustype"] as MovieClip;
         spSummonIcon = mcIcon["msicon"];
         mcSummon = spSummonIcon["mcSummon"];
         mcSummon.gotoAndStop(1);
         TipsManager.getInstance().removeTips(mcSummon);
         spLargeSkillIcon = mcIcon["lsicon"];
         txtLargeSkillName = spLargeSkillIcon.getChildByName("lsname") as TextField;
         spDragonSkillIcon = mcIcon["dsicon"];
         txtDragonSkillName = spDragonSkillIcon.getChildByName("dsname") as TextField;
         btnSummon = spSummonIcon["btnSummon"];
         spYuanliSkillIcon = mcIcon["ysicon"];
         txtYuanliSkillName = spYuanliSkillIcon.getChildByName("ysname") as TextField;
         spYuanSkillNotOpen = spYuanliSkillIcon["spYuanSkillNotOpen"];
         spPsychicsSkillIcon = mcIcon["pcsicon"];
         txtPsychicsSkillName = spPsychicsSkillIcon.getChildByName("pcsname") as TextField;
         dictionary = ServiceContainer.getService(IPetDictionaryDataService);
         data = dictionary.getDataItemByRaceId(raceId);
         TipsManager.getInstance().removeTips(spDragonSkillIcon);
         TipsManager.getInstance().removeTips(spHeroSkillIcon);
         TipsManager.getInstance().removeTips(spNormalSkillIcon);
         TipsManager.getInstance().removeTips(spUniqueSkillIcon);
         TipsManager.getInstance().removeTips(spPsychicsSkillIcon);
         if(newSkillIconInfo == null)
         {
            newSkillIconInfo = new NewSkillIconInfo(ICON_POINT.x,ICON_POINT.y,ICON_HERO_POINT.x,ICON_HERO_POINT.y,ICON_CALL_POINT.x,ICON_CALL_POINT.y,ICON_LARGE_POINT.x,ICON_LARGE_POINT.y,ICON_DRAGON_POINT.x,ICON_DRAGON_POINT.y,ICON_YUANLI_POINT.x,ICON_YUANLI_POINT.y,ICON_PSYCHICS_POINT.x,ICON_PSYCHICS_POINT.y);
         }
         if(data != null)
         {
            spSummonIcon.visible = false;
            spHeroSkillIcon.visible = false;
            spLargeSkillIcon.visible = false;
            spDragonSkillIcon.visible = false;
            spYuanliSkillIcon.visible = false;
            spPsychicsSkillIcon.visible = false;
            nowHasHeroSkill = data.heroSkillNo > 0 ? true : false;
            nowHasYuanliSkill = data.yuanLiSkillNo > 0 ? true : false;
            nowHasPsychicsSkill = data.psychicsSkillNo > 0 ? true : false;
            if(summonedPetRaceId > 0 || Boolean(data.isSummonerPet()))
            {
               spSummonIcon.visible = true;
               spNormalSkillIcon.x = newSkillIconInfo.spNormalSkillIcon_CallX;
               spUniqueSkillIcon.x = newSkillIconInfo.spUniqueSkillIcon_CallX;
               if(summonedPetRaceId > 0)
               {
                  mcSummon.gotoAndStop(2);
                  TipsManager.getInstance().removeTips(mcSummon);
                  define = battleConfig.getSummonDefine(raceId,summonedPetRaceId);
                  if(define != null)
                  {
                     TipsManager.getInstance().addCustomTips(mcSummon,getMcTips("召唤特效",define.skillDescription));
                  }
                  else
                  {
                     TipsManager.getInstance().addCustomTips(mcSummon,getMcTips("无效契约","当前契约处于无效状态，将召唤师神属后即可生效"));
                  }
                  petIcon = mcSummon["pet"]["container"];
                  removeAllChild(petIcon);
                  ServiceContainer.instance.tryGetService(IPetIcon,function onGetService(param1:IPetIcon, param2:Object):void
                  {
                     petContainer = param1.getPetIcon(summonedPetRaceId,PetIconType.FIGHT);
                     if(petIcon != null)
                     {
                        petIcon.addChild(petContainer);
                     }
                  });
               }
            }
            else if(nowHasHeroSkill)
            {
               spHeroSkillIcon.visible = true;
               spNormalSkillIcon.x = newSkillIconInfo.spNormalSkillIcon_HeroX;
               spUniqueSkillIcon.x = newSkillIconInfo.spUniqueSkillIcon_HeroX;
            }
            else if(data.isLargePet())
            {
               spLargeSkillIcon.visible = true;
               spNormalSkillIcon.x = newSkillIconInfo.spNormalSkillIcon_LargeX;
               spUniqueSkillIcon.x = newSkillIconInfo.spUniqueSkillIcon_LargeX;
            }
            else if(data.isDragonJob())
            {
               spDragonSkillIcon.visible = true;
               spNormalSkillIcon.x = newSkillIconInfo.spNormalSkillIcon_DragonX;
               spUniqueSkillIcon.x = newSkillIconInfo.spUniqueSkillIcon_DragonX;
            }
            else if(nowHasYuanliSkill)
            {
               spYuanliSkillIcon.visible = true;
               petDataService = ServiceContainer.getService(IPetDataService);
               if(petBriefInfo != null)
               {
                  if(StringUtil.isNullOrEmpty(petBriefInfo.equipmentSlotSequence))
                  {
                     spYuanSkillNotOpen.visible = true;
                  }
                  else
                  {
                     spYuanSkillNotOpen.visible = !petDataService.isYuanliSkillOpen(petBriefInfo);
                  }
               }
               else
               {
                  myPetInfo = petDataService.getMyPetByPetId(petId);
                  if(myPetInfo != null)
                  {
                     spYuanSkillNotOpen.visible = !petDataService.isYuanliSkillOpen(myPetInfo);
                  }
                  else
                  {
                     spYuanSkillNotOpen.visible = false;
                  }
               }
               spNormalSkillIcon.x = newSkillIconInfo.spNormalSkillIcon_YuanliX;
               spUniqueSkillIcon.x = newSkillIconInfo.spUniqueSkillIcon_YuanliX;
            }
            else if(nowHasPsychicsSkill)
            {
               spPsychicsSkillIcon.visible = true;
               spNormalSkillIcon.x = newSkillIconInfo.spNormalSkillIcon_PsychicsX;
               spUniqueSkillIcon.x = newSkillIconInfo.spUniqueSkillIcon_PsychicsX;
            }
            else if(txtNormalSkillName == null || txtUniqueSkillName == null)
            {
               spNormalSkillIcon.x = ICON_POINT_WITHOUT_TEXT.x;
               spUniqueSkillIcon.x = ICON_POINT_WITHOUT_TEXT.y;
            }
            else
            {
               spNormalSkillIcon.x = newSkillIconInfo.spNormalSkillIcon_InitX;
               spUniqueSkillIcon.x = newSkillIconInfo.spUniqueSkillIcon_InitX;
            }
         }
         if(txtNormalSkillName == null)
         {
            txtNormalSkillName = new TextField();
         }
         if(txtUniqueSkillName == null)
         {
            txtUniqueSkillName = new TextField();
         }
         txtHeroSkillName.text = "";
         txtNormalSkillName.text = "";
         txtUniqueSkillName.text = "";
         txtDragonSkillName.text = "";
         txtYuanliSkillName.text = "";
         txtPsychicsSkillName.text = "";
         spNormalSkillSign.visible = false;
         spUniqueSkillSign.visible = false;
         mcNormalSkillType.gotoAndStop(2);
         if(raceId < 0)
         {
            if(container != null && !hasRes)
            {
               removeAllChild(container);
            }
            return;
         }
         if(nowHasYuanliSkill)
         {
            yuanliSkillDefine = battleConfig.getSkillDefineById(data.yuanLiSkillNo);
            txtYuanliSkillName.text = yuanliSkillDefine.name;
            notOpenDescription = yuanliSkillDefine.description.split("@")[0];
            openDescription = yuanliSkillDefine.description.split("@")[1];
            if(spYuanSkillNotOpen.visible)
            {
               TipsManager.getInstance().removeTips(spYuanliSkillIcon);
               TipsManager.getInstance().addCustomTips(spYuanliSkillIcon,getMcTips(yuanliSkillDefine.name,notOpenDescription,-1,65535));
            }
            else
            {
               TipsManager.getInstance().removeTips(spYuanliSkillIcon);
               TipsManager.getInstance().addCustomTips(spYuanliSkillIcon,getMcTips(yuanliSkillDefine.name,openDescription,-1,65535));
            }
         }
         dragonJobSkillId = int(data.dragonJobSkillNo);
         if(dragonJobSkillId > 0)
         {
            dragonJobSkillDefine = battleConfig.getSkillDefineById(dragonJobSkillId);
            txtDragonSkillName.text = dragonJobSkillDefine.name;
            TipsManager.getInstance().addCustomTips(spDragonSkillIcon,getMcTips(dragonJobSkillDefine.name,dragonJobSkillDefine.description,-1,65535));
         }
         largeSkillId = int(data.largeSkillNo);
         if(largeSkillId > 0)
         {
            largeSkillDefine = battleConfig.getSkillDefineById(largeSkillId);
            txtLargeSkillName.text = largeSkillDefine.name;
            showLarge = getShowLargeMc(data);
            TipsManager.getInstance().addCustomTips(spLargeSkillIcon,getMcTips(largeSkillDefine.name,largeSkillDefine.description,-1,65535,0,showLarge));
         }
         heroSkillId = int(data.heroSkillNo);
         if(heroSkillId > 0)
         {
            heroSkillDefine = battleConfig.getSkillDefineById(heroSkillId);
            txtHeroSkillName.text = heroSkillDefine.name;
            if(addSkillTips)
            {
               TipsManager.getInstance().addCustomTips(spHeroSkillIcon,getMcTips(heroSkillDefine.name,heroSkillDefine.description,-1,65535));
            }
         }
         psychicsSkillId = int(data.psychicsSkillNo);
         if(psychicsSkillId > 0)
         {
            psychicsSkillDefine = battleConfig.getSkillDefineById(psychicsSkillId);
            txtPsychicsSkillName.text = psychicsSkillDefine.name;
            if(addSkillTips && addPsychisSkillTip)
            {
               _container = container == null ? mcIcon : container;
               formationServcie = ServiceContainer.getService(IFormationService);
               psychicsSkillIdDefine = formationServcie.getPsychicsSkillDefinesById(psychicsSkillId)[0];
               if(psychicsSkillIdDefine == null)
               {
                  throw new Error("PsychicsSkillConfig 未配置：" + psychicsSkillId);
               }
               calledPetRaceId = int(psychicsSkillIdDefine.psychicsCalledPetRaceId);
               calletPetPddi = dictionary.getDataItemByRaceId(calledPetRaceId);
               calledPetInfoMc = getPsychicsCallPet(calletPetPddi);
               phsychicsTip = getMcTips(psychicsSkillDefine.name,psychicsSkillDefine.description,-1,65535,1,calledPetInfoMc);
               TipsManager.getInstance().addFocusedArtTips(spPsychicsSkillIcon,phsychicsTip);
            }
         }
         normalSkillDefine = battleConfig.getSkillDefineById(data.norSkillNo);
         normalSkillTagFrame = 1;
         if(isMagicSkill(normalSkillDefine))
         {
            mcNormalSkillType.gotoAndStop(data.isGodJob() ? 3 : 1);
            normalSkillTagFrame = data.isGodJob() ? SKILL_TAG_FRAME_SMAG : SKILL_TAG_FRAME_MAG;
         }
         else
         {
            mcNormalSkillType.gotoAndStop(data.isGodJob() ? 4 : 2);
            normalSkillTagFrame = data.isGodJob() ? SKILL_TAG_FRAME_SPHY : SKILL_TAG_FRAME_PHY;
         }
         txtNormalSkillName.text = normalSkillDefine.name;
         if(normalSkillDefine.isBossSkill)
         {
            spNormalSkillSign.visible = true;
         }
         else
         {
            spNormalSkillSign.visible = false;
         }
         norByte = new ByteArray();
         norByte.writeUTFBytes(normalSkillDefine.name);
         if(norByte.length > 15)
         {
            txtNormalSkillName.y = 12.6;
         }
         else
         {
            txtNormalSkillName.y = 19.6;
         }
         uniqueSkillDefine = null;
         uniqueFrame = 1;
         uniqueSkillTagFrame = SKILL_TAG_FRAME_ULT;
         isMagic = isMagicSkill(normalSkillDefine);
         if(data.isGodJob())
         {
            skillNo = 0;
            if(data.ultSkillNo > 0)
            {
               skillNo = int(data.ultSkillNo);
               uniqueFrame = isMagic ? 2 : 3;
            }
            else
            {
               skillNo = int(data.ultSuperSkillNo);
               uniqueFrame = isMagic ? 4 : 5;
            }
            uniqueSkillTagFrame = isMagic ? SKILL_TAG_FRAME_SMAG : SKILL_TAG_FRAME_SPHY;
            uniqueSkillDefine = battleConfig.getSkillDefineById(skillNo);
         }
         else
         {
            uniqueSkillDefine = battleConfig.getSkillDefineById(data.ultSkillNo);
         }
         mcUniqueSkillType.gotoAndStop(uniqueFrame);
         if(uniqueSkillDefine.isBossSkill)
         {
            spUniqueSkillSign.visible = true;
         }
         else
         {
            spUniqueSkillSign.visible = false;
         }
         txtUniqueSkillName.text = uniqueSkillDefine.name;
         byte = new ByteArray();
         byte.writeUTFBytes(uniqueSkillDefine.name);
         if(byte.length > 15)
         {
            txtUniqueSkillName.y = 12.6;
         }
         else
         {
            txtUniqueSkillName.y = 19.6;
         }
         if(addSkillTips)
         {
            TipsManager.getInstance().addCustomTips(spNormalSkillIcon,getMcTips(normalSkillDefine.name,normalSkillDefine.description,normalSkillTagFrame));
            TipsManager.getInstance().addCustomTips(spUniqueSkillIcon,getMcTips(uniqueSkillDefine.name,uniqueSkillDefine.description,uniqueSkillTagFrame));
         }
         if(container != null && !hasRes)
         {
            removeAllChild(container);
            container.addChild(mcIcon);
         }
         if(isShowSummonPanel)
         {
            btnSummon.mouseEnabled = true;
         }
         else
         {
            btnSummon.mouseEnabled = false;
         }
         if(!_summonMap.containsKey(btnSummon))
         {
            _summonMap.add(btnSummon,petId);
            btnSummon.addEventListener(MouseEvent.CLICK,onClickSummon);
            btnSummon.addEventListener(Event.REMOVED_FROM_STAGE,onRemoveSummon);
         }
         else
         {
            _summonMap.add(btnSummon,petId);
         }
      }
      
      private static function isMagicSkill(param1:SkillDefine) : Boolean
      {
         return param1.type2 == SkillTypes.MAGIC || param1.type2 == SkillTypes.SUPER_MAGIC;
      }
      
      private static function getShowLargeMc(param1:PetDictionaryDataItem) : MovieClip
      {
         var _loc2_:Class = getDefinitionByName("mmo.interacthelper.newskillIcon.LargeIcon_res") as Class;
         var _loc3_:* = new _loc2_();
         _loc3_.gotoAndStop(param1.gridType);
         var _loc4_:IPetIcon = ServiceContainer.getService(IPetIcon);
         Sprite(_loc3_["ic"]).addChild(_loc4_.getPetIcon(param1.raceId,PetIconType.NO_POSTER,60,120));
         return _loc3_;
      }
      
      private static function getPsychicsCallPet(param1:PetDictionaryDataItem) : MovieClip
      {
         var _loc2_:Class = getDefinitionByName("mmo.interacthelper.newskillIcon.PsychicsCalledPet_res") as Class;
         var _loc3_:MovieClip = new _loc2_();
         var _loc4_:Sprite = _loc3_["skillIcontainer"];
         var _loc5_:TextField = _loc3_["txtPetName"];
         _loc5_.text = param1.orgName;
         var _loc6_:IInteractHelper = ServiceContainer.getService(IInteractHelper);
         _loc6_.addNewSkillIcon(_loc4_,param1.raceId);
         _loc4_.scaleX = _loc4_.scaleY = 0.85;
         var _loc7_:IPetIcon = ServiceContainer.getService(IPetIcon);
         Sprite(_loc3_["ic"]).mouseChildren = false;
         Sprite(_loc3_["ic"]).mouseEnabled = false;
         Sprite(_loc3_["ic"]).addChild(_loc7_.getPetIcon(param1.raceId,PetIconType.NO_POSTER,0,200));
         return _loc3_;
      }
      
      private static function removeAllChild(param1:Sprite) : void
      {
         while(param1.numChildren > 0)
         {
            param1.removeChildAt(0);
         }
      }
      
      private static function getMcTips(param1:String, param2:String, param3:int = -1, param4:uint = 0, param5:int = 0, param6:MovieClip = null) : Sprite
      {
         var _loc7_:Class = getDefinitionByName("mmo.interacthelper.newskillIcon.Tips_res" + param5) as Class;
         var _loc8_:Sprite = new _loc7_();
         var _loc9_:Sprite = _loc8_["mcBack"];
         var _loc10_:MovieClip = _loc8_["mcSkillTag"];
         if(param3 == DEFAULT_SKILL_TAG_FRAME)
         {
            _loc10_.visible = false;
         }
         else
         {
            _loc10_.gotoAndStop(param3);
         }
         var _loc11_:TextField = _loc8_["txtTitle"];
         var _loc12_:TextField = _loc8_["txtDescribe"];
         _loc11_.htmlText = param1;
         _loc12_.htmlText = Translator.translate(param2);
         if(param5 == 1)
         {
            _loc12_.height = (_loc12_.numLines - 1) * 25 + 18;
         }
         else
         {
            _loc12_.height = (_loc12_.numLines - 1) * 14 + 16;
         }
         var _loc13_:Number = 0;
         if(param6 != null)
         {
            _loc8_.addChild(param6);
            DisplayUtil.alignDisplay(param6,_loc8_,"01");
            param6.y = _loc12_.y + _loc12_.height + 10;
            _loc13_ = param6.height + 5;
         }
         if(param5 == 1)
         {
            _loc9_.height = _loc12_.numLines * 25 + 27 + _loc13_;
         }
         else
         {
            _loc9_.height = _loc12_.numLines * 14 + 27 + _loc13_;
         }
         _loc9_.y = 0;
         return _loc8_;
      }
      
      private static function onClickSummon(param1:MouseEvent) : void
      {
         var petId:int = 0;
         var evt:MouseEvent = param1;
         var btnSummon:SimpleButton = evt.currentTarget as SimpleButton;
         if(btnSummon)
         {
            petId = int(_summonMap.getValue(btnSummon));
            ModalDialogManager.getInstance().clearAll();
            ProgressFullSprite.show();
            ServiceContainer.instance.tryGetService(ISummonService,function(param1:ISummonService, param2:Object):void
            {
               ProgressFullSprite.close();
               param1.showSummonPanel(petId);
            });
         }
      }
      
      private static function onRemoveSummon(param1:Event) : void
      {
         var _loc2_:SimpleButton = param1.currentTarget as SimpleButton;
         _loc2_.removeEventListener(MouseEvent.CLICK,onClickSummon);
         _loc2_.removeEventListener(Event.REMOVED_FROM_STAGE,onRemoveSummon);
         _summonMap.remove(_loc2_);
      }
   }
}

