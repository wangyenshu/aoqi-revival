// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.unifiedicon
{
   import com.fairygui.GComponent;
   import flash.display.DisplayObject;
   import flash.display.SimpleButton;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.system.ApplicationDomain;
   import mmo.common.DisplayUtil;
   import mmo.common.SplitUtil;
   import mmo.common.utils.tips.TipsHelper;
   import mmo.common.utils.tips.TipsManager;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.avatar.IAvatarService;
   import mmo.interfaces.equipment4pet.Equipment4Pet;
   import mmo.interfaces.equipment4pet.IEquipment4PetService;
   import mmo.interfaces.legend.ILegendItemDefine;
   import mmo.interfaces.legend.ILegendItemLevelDefine;
   import mmo.interfaces.legend.ILegendService;
   import mmo.interfaces.material.IMaterialFactory;
   import mmo.interfaces.material.IMaterialService;
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.clothes.IClothesService;
   import mmo.interfaces.material.equipment4pet.IEquipment4PetItemService;
   import mmo.interfaces.material.legend.ILegendItemService;
   import mmo.interfaces.material.openablepackage.IOpenablePackageService;
   import mmo.interfaces.material.openablepackage.OpenablePackage;
   import mmo.interfaces.material.usercardskin.IUserCardSkinService;
   import mmo.interfaces.material.view.IMaterialViewLoader;
   import mmo.interfaces.pet.data.IPetDataService;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   import mmo.interfaces.pet.peticon.PetIconContainer;
   import mmo.interfaces.pet.peticon.PetIconType;
   import mmo.interfaces.strengthencombo.IStrengthenComboService;
   import mmo.interfaces.strengthencombo.StrengthenComboItem;
   import mmo.interfaces.title.ITitleService;
   import mmo.interfaces.title.TitleItem;
   import mmo.play.globalfunctions.forSvc;
   
   public class UnifiedIconLoader
   {
      
      public static const NORMAL_ICON_SIZE:int = 60;
      
      public static const LEGEND_STONE_SIZE:Array = [98.3,108.15];
      
      public static const RES_FILE_URL:String = "library_res/unifiedicon_res";
      
      public static const ICON_TYPE_SUIT:int = -1;
      
      public static const ICON_TYPE_MultiClothes:int = -2;
      
      public function UnifiedIconLoader()
      {
         super();
      }
      
      public static function setIcon(param1:*, param2:*, param3:Number = 60, param4:Boolean = true, param5:Boolean = true, param6:ApplicationDomain = null) : UnifiedIcon
      {
         if(param1 == null)
         {
            return null;
         }
         DisplayUtil.clearContainer(param1,true);
         var _loc7_:UnifiedIcon = new UnifiedIcon(param2,param4,param5,param6);
         _loc7_.setSize(param3);
         if(param1 is GComponent)
         {
            param1.addChild(_loc7_.asCom);
         }
         else
         {
            param1.addChild(_loc7_);
         }
         return _loc7_;
      }
      
      public static function setIconC(param1:*, param2:*, param3:ApplicationDomain, param4:Number = -1, param5:Boolean = true, param6:Boolean = true) : void
      {
         UnifiedIconLoader.setIcon(param1,param2,param4 > 0 ? param4 : 60,param5,param6,param3);
      }
      
      internal static function parseInfo2Arr(param1:String) : Array
      {
         var _loc2_:Array = param1.split(":");
         _loc2_[0] = parseInt(_loc2_[0]);
         var _loc3_:int = 1;
         while(_loc3_ < _loc2_.length)
         {
            if(int(_loc2_[_loc3_]) != 0)
            {
               _loc2_[_loc3_] = parseInt(_loc2_[_loc3_]);
            }
            _loc3_++;
         }
         return _loc2_;
      }
      
      internal static function getSingleMaterialIcon(param1:String, param2:ApplicationDomain) : Sprite
      {
         var icon:Sprite = null;
         var data:Array = null;
         var pic:PetIconContainer = null;
         var legendSvc:ILegendService = null;
         var define:ILegendItemDefine = null;
         var level:* = undefined;
         var levelDefine:* = undefined;
         var stoneIcon:Sprite = null;
         var ridePetCardViewLoader:IMaterialViewLoader = null;
         var mvl:IMaterialViewLoader = null;
         var strInfo:String = param1;
         var domain:ApplicationDomain = param2;
         icon = new Sprite();
         data = parseInfo2Arr(strInfo);
         if(data[0] == ICON_TYPE_SUIT)
         {
            forSvc(IAvatarService,function(param1:IAvatarService):void
            {
               var _loc2_:Sprite = param1.getSuitView(data[1],null,NORMAL_ICON_SIZE,NORMAL_ICON_SIZE,data[3],true,false,true);
               icon.addChild(_loc2_);
            });
         }
         else if(data[0] == ICON_TYPE_MultiClothes)
         {
            forSvc(IAvatarService,function(param1:IAvatarService):void
            {
               var _loc2_:String = data[1];
               var _loc3_:Array = SplitUtil.splitToInt(_loc2_,";");
               var _loc4_:Sprite = param1.getMultiClothesView(_loc3_,null,NORMAL_ICON_SIZE,NORMAL_ICON_SIZE,false,true,false,true);
               icon.addChild(_loc4_);
            });
         }
         else if(data[0] == MaterialTypes.TYPE_PET)
         {
            pic = new PetIconContainer(data[1],PetIconType.FANG,0,0);
            pic.x = pic.y = NORMAL_ICON_SIZE / 2;
            icon.addChild(pic);
         }
         else if(data[0] == MaterialTypes.LEGEND_STONE)
         {
            legendSvc = ServiceContainer.getService(ILegendService);
            define = legendSvc.getItemDefine(data[1]);
            if(define.levels > 0)
            {
               level = Boolean(data[2]) && data[2] > 0 ? data[2] : 1;
               levelDefine = define.levelDefine(level);
               stoneIcon = legendSvc.getStoneIcon(levelDefine,{
                  "levelsVisible":(data[4] == undefined ? true : data[4]),
                  "usingProgress":data[5]
               });
               stoneIcon.scaleX = stoneIcon.scaleY = NORMAL_ICON_SIZE / Math.max(LEGEND_STONE_SIZE[0],LEGEND_STONE_SIZE[1]);
               stoneIcon.x = stoneIcon.y = NORMAL_ICON_SIZE / 2;
               icon.addChild(stoneIcon);
            }
            else
            {
               forSvc(ILegendItemService,function(param1:ILegendItemService):void
               {
                  param1.setView(icon,data[1],domain,data.slice(3));
               });
            }
         }
         else if(data[0] == MaterialTypes.EQUIPMENT4PET_ITEM)
         {
            forSvc(IEquipment4PetItemService,function(param1:IEquipment4PetItemService):void
            {
               var e4pItemSvc:IEquipment4PetItemService = param1;
               forSvc(IEquipment4PetService,function(param1:IEquipment4PetService):void
               {
                  if(param1.getEquipmentInfoByDefineId(data[1]).canEquip)
                  {
                     e4pItemSvc.setView(icon,data[1],domain,{
                        "level":data[2],
                        "type":(data[4] == undefined ? 2 : data[4])
                     });
                  }
                  else
                  {
                     e4pItemSvc.setView(icon,data[1],domain);
                  }
               });
            });
         }
         else if(data[0] == MaterialTypes.TYPE_TITLE)
         {
            forSvc(ITitleService,function(param1:ITitleService):void
            {
               var _loc2_:Sprite = param1.getTitleSpriteById(data[1]);
               _loc2_.scaleX = _loc2_.scaleY = 60 / 120;
               _loc2_.x = _loc2_.y = 60 / 2;
               icon.addChild(_loc2_);
            });
         }
         else if(data[0] == MaterialTypes.RIDE_PET_CARD)
         {
            ridePetCardViewLoader = ServiceContainer.getService(IMaterialViewLoader) as IMaterialViewLoader;
            ridePetCardViewLoader.getView(data[0],data[1],0,0,function(param1:DisplayObject):void
            {
               var _loc2_:int = 65;
               var _loc3_:int = 40;
               icon.addChild(param1);
               if(param1.width > _loc2_ || param1.height > _loc2_)
               {
                  DisplayUtil.scaleDisplay(param1,_loc2_,_loc2_,true);
               }
               else if(param1.width < _loc3_ && param1.height < _loc3_)
               {
                  DisplayUtil.scaleDisplay(param1,_loc3_,_loc3_,true);
               }
               DisplayUtil.middleDisplay(param1,_loc2_,_loc2_);
            });
         }
         else
         {
            mvl = ServiceContainer.getService(IMaterialViewLoader) as IMaterialViewLoader;
            mvl.setView(icon,data[0],data[1],domain,data.slice(3));
         }
         icon.name = "unifiedIcon_" + strInfo;
         return icon;
      }
      
      internal static function getStrengthenComboIcon(param1:String) : Sprite
      {
         var icon:Sprite = null;
         var strInfo:String = param1;
         icon = new Sprite();
         forSvc(IStrengthenComboService,function(param1:IStrengthenComboService):*
         {
            var _loc2_:StrengthenComboItem = StrengthenComboItem.createByString(strInfo);
            var _loc3_:Sprite = param1.getStrengthenItemIcon(_loc2_);
            _loc3_.x = _loc3_.y = NORMAL_ICON_SIZE / 2;
            icon.addChild(_loc3_);
         });
         return icon;
      }
      
      internal static function setSingleMaterialIconTips(param1:Sprite, param2:String, param3:ApplicationDomain) : void
      {
         var data:Array = null;
         var petDictionarySvc:IPetDictionaryDataService = null;
         var item:PetDictionaryDataItem = null;
         var legendSvc:ILegendService = null;
         var define:ILegendItemDefine = null;
         var lvDef:ILegendItemLevelDefine = null;
         var e4p:Equipment4Pet = null;
         var title:String = null;
         var content:String = null;
         var usSvc:IUserCardSkinService = null;
         var spTips:Sprite = null;
         var titleSvc:ITitleService = null;
         var titleItem:TitleItem = null;
         var openablePackageService:IOpenablePackageService = null;
         var openablePackage:OpenablePackage = null;
         var materialFactory:IMaterialFactory = null;
         var materialSerivce:IMaterialService = null;
         var mt:Material = null;
         var icon:Sprite = param1;
         var info:String = param2;
         var domain:ApplicationDomain = param3;
         data = parseInfo2Arr(info);
         if(data[0] == ICON_TYPE_SUIT)
         {
            forSvc(IClothesService,function(param1:IClothesService):void
            {
               var _loc2_:String = param1.getSuitDataById(data[1]).clothesList.join(";");
               TipsManager.getInstance().addClothesTips(icon,_loc2_,domain);
            });
         }
         else if(data[0] == ICON_TYPE_MultiClothes)
         {
            forSvc(IAvatarService,function(param1:IAvatarService):void
            {
               var _loc2_:String = data[1];
               TipsManager.getInstance().addClothesTips(icon,_loc2_,domain);
            });
         }
         else if(data[0] == MaterialTypes.TYPE_PET)
         {
            petDictionarySvc = forSvc(IPetDictionaryDataService);
            item = petDictionarySvc.getDataItemByRaceId(data[1]);
            if(Boolean(data[3]))
            {
               addBtnPetInfo(icon,data);
            }
            else
            {
               TipsManager.getInstance().addComplexTips(icon,item.orgName,item.desc);
            }
         }
         else if(Boolean(data[0] == MaterialTypes.LEGEND_STONE) && Boolean(data[2]) && data[2] > 0)
         {
            legendSvc = ServiceContainer.getService(ILegendService);
            define = legendSvc.getItemDefine(data[1]);
            lvDef = define.levelDefine(data[2]);
            TipsManager.getInstance().addCustomTips(icon,legendSvc.getItemTips(lvDef));
         }
         else if(Boolean(data[0] == MaterialTypes.EQUIPMENT4PET_ITEM) && Boolean(data[2]) && data[2] > 0)
         {
            e4p = new Equipment4Pet(0,data[1],0,data[2]);
            title = e4p.info.getTitleDesc(e4p.level);
            content = e4p.info.getContentDesc(e4p.level,null,false);
            TipsManager.getInstance().addComplexTipsByRes(icon,title,content,"mmo.stargod.CommonTips_res");
         }
         else if(data[0] == MaterialTypes.USERCARD_SKIN)
         {
            usSvc = ServiceContainer.getService(IUserCardSkinService);
            spTips = usSvc.getTinyView(data[1],domain);
            TipsManager.getInstance().addCustomTips(icon,spTips);
         }
         else if(data[0] == MaterialTypes.TYPE_TITLE)
         {
            titleSvc = forSvc(ITitleService);
            titleItem = titleSvc.getTitleItemById(data[1]);
            TipsManager.getInstance().addComplexTips(icon,titleItem.titleName,titleItem.titleDesc);
         }
         else if(data[0] == MaterialTypes.TYPE_OPENABLE_PACK)
         {
            openablePackageService = forSvc(IOpenablePackageService);
            openablePackage = openablePackageService.getPackageById(data[1]);
            addMagnifierBtn(icon,openablePackage,domain);
            TipsManager.getInstance().addComplexTips(icon,openablePackage.name,openablePackage.description);
         }
         else if(data[0] == MaterialTypes.BATTLE_LOADING_STYLE)
         {
            TipsManager.getInstance().addBattleLoadingStyleTips(icon,data[1]);
         }
         else
         {
            materialFactory = ServiceContainer.getService(IMaterialFactory);
            materialSerivce = materialFactory.getService(data[0]);
            mt = materialSerivce.getMaterialById(data[1]);
            if(data[0] == MaterialTypes.CLOTHES)
            {
               TipsManager.getInstance().addClothesTips(icon,data[1] + "",domain);
            }
            else if(data[0] == MaterialTypes.NICKNAMECARD)
            {
               TipsManager.getInstance().addNickNameCardTips(icon,int(data[1]),domain);
            }
            else if(data[0] == MaterialTypes.CHAT_BUBBLE)
            {
               TipsManager.getInstance().addChatBubbleTips(icon,int(data[1]),domain);
            }
            else
            {
               if(mt == null)
               {
                  throw new Error("Can not add material tips, no definition: " + info);
               }
               TipsHelper.addNormal(icon,mt.materialType,mt.id,-1,true);
            }
         }
      }
      
      private static function addBtnPetInfo(param1:Sprite, param2:Array) : void
      {
         var btn:SimpleButton = null;
         var raceId:int = 0;
         var addToStage:Function = null;
         var removeFromStage:Function = null;
         var onClick:Function = null;
         var icon:Sprite = param1;
         var data:Array = param2;
         addToStage = function(param1:Event):void
         {
            btn.removeEventListener(Event.ADDED_TO_STAGE,addToStage);
            btn.addEventListener(Event.REMOVED_FROM_STAGE,removeFromStage);
            btn.addEventListener(MouseEvent.CLICK,onClick);
         };
         removeFromStage = function(param1:Event):void
         {
            btn.removeEventListener(Event.DEACTIVATE,removeFromStage);
            btn.removeEventListener(MouseEvent.CLICK,onClick);
         };
         onClick = function(param1:MouseEvent):void
         {
            var evt:MouseEvent = param1;
            forSvc(IPetDataService,function(param1:IPetDataService):void
            {
               param1.showPetInfoPanelByRaceId(raceId);
            });
         };
         btn = UnifiedIconHelper.createButton(NORMAL_ICON_SIZE,NORMAL_ICON_SIZE);
         raceId = int(data[1]);
         var addListener:Boolean = Boolean(data[4]) && data[4] > 0;
         btn.name = "btnPetInfo_" + raceId;
         TipsManager.getInstance().addTips(btn,"精灵解析");
         if(addListener)
         {
            btn.addEventListener(Event.ADDED_TO_STAGE,addToStage);
         }
         icon.addChild(btn);
      }
      
      private static function addMagnifierBtn(param1:Sprite, param2:OpenablePackage, param3:ApplicationDomain) : void
      {
         var icon:Sprite = param1;
         var openablePackage:OpenablePackage = param2;
         var domain:ApplicationDomain = param3;
         var dm:* = domain == null ? ApplicationDomain.currentDomain : domain;
         UnifiedIconHelper.getMagnifier(dm,function(param1:Sprite):void
         {
            var btn:SimpleButton = null;
            var addToStage:Function = null;
            var removeFromStage:Function = null;
            var onClick:Function = null;
            var button:Sprite = param1;
            addToStage = function(param1:Event):void
            {
               btn.removeEventListener(Event.ADDED_TO_STAGE,addToStage);
               btn.addEventListener(Event.REMOVED_FROM_STAGE,removeFromStage);
               btn.addEventListener(MouseEvent.CLICK,onClick);
            };
            removeFromStage = function(param1:Event):void
            {
               btn.removeEventListener(Event.REMOVED_FROM_STAGE,removeFromStage);
               btn.removeEventListener(MouseEvent.CLICK,onClick);
            };
            onClick = function(param1:MouseEvent):void
            {
               var evt:MouseEvent = param1;
               forSvc(IOpenablePackageService,function(param1:IOpenablePackageService):void
               {
                  param1.showOpenablePackagePreview(openablePackage);
               });
            };
            btn = button.getChildByName("btnDetail") as SimpleButton;
            TipsManager.getInstance().addTips(btn,"礼包内容");
            btn.addEventListener(Event.ADDED_TO_STAGE,addToStage);
            icon.addChild(btn);
         });
      }
   }
}

