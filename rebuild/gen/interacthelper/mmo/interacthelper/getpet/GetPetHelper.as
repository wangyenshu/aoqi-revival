// LATER: decompiled from the live interact/interacthelper (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.interacthelper.getpet
{
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.IBitmapDrawable;
   import flash.display.SimpleButton;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.geom.Matrix;
   import flash.geom.Rectangle;
   import mmo.common.DisplayUtil;
   import mmo.common.EventBinder;
   import mmo.common.JsProxy;
   import mmo.common.NumberUtil;
   import mmo.common.ProgressFullSprite;
   import mmo.common.dialog.NewDialog;
   import mmo.common.utils.panel.helper.ClickHelper;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.common.utils.share.ShareType;
   import mmo.common.utils.share.ShareUtil;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.interacthelper.IInteractHelper;
   import mmo.interfaces.pet.data.IPetDataService;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   import mmo.interfaces.pet.peticon.IPetIcon;
   import mmo.interfaces.pet.peticon.PetIconContainer;
   import mmo.interfaces.pet.peticon.PetIconType;
   import mmo.interfaces.petcollection.IPetCollection;
   import mmo.loader.LoaderContainer;
   import mmo.play.dialog.InteractUtil;
   import mmo.region.RegionInfo;
   import mmo.region.Translator;
   
   public class GetPetHelper
   {
      
      private static const SHARE_WORD:Array = Translator.translateArray(["我的天哪！我在《奥奇传说》中力压众人！获得了精灵#petName#","哈哈哈！我在《奥奇传说》中轻轻松松就获得了精灵#petName#","还有谁！我在《奥奇传说》中勇比子龙，获得了精灵#petName#"]);
      
      public function GetPetHelper()
      {
         super();
      }
      
      public static function setRes(param1:Sprite, param2:int, param3:int, param4:int = 5000, param5:Number = 1, param6:Number = 0.9) : void
      {
         var res:Sprite = param1;
         var raceId:int = param2;
         var rank:int = param3;
         var maxRank:int = param4;
         var petScale:Number = param5;
         var skillScale:Number = param6;
         ProgressFullSprite.show();
         ServiceContainer.instance.tryGetService(IPetCollection,function(param1:IPetCollection, param2:Object):void
         {
            var _loc9_:IPetDataService = null;
            ProgressFullSprite.close();
            var _loc3_:IInteractHelper = ServiceContainer.getService(IInteractHelper);
            var _loc4_:IPetDictionaryDataService = ServiceContainer.getService(IPetDictionaryDataService);
            var _loc5_:PetDictionaryDataItem = _loc4_.getDataItemByRaceId(raceId);
            var _loc6_:int = int(param1.getMaxZDL(_loc5_));
            if(res["mcTitle"])
            {
               if(maxRank > 0 && rank > 0 && rank <= maxRank)
               {
                  res["mcTitle"].gotoAndStop(1);
                  if(res["mcTitle"]["mcRank"])
                  {
                     _loc9_ = ServiceContainer.getService(IPetDataService);
                     rank -= _loc9_.getPetDataItemByRaceId(raceId).rankSub;
                     if(rank <= 0)
                     {
                        rank = 1;
                     }
                     NumberUtil.instance.setArtNum(res["mcTitle"]["mcRank"],rank);
                  }
                  if(res["mcTitle"]["txtRank"])
                  {
                     res["mcTitle"]["txtRank"].text = rank;
                  }
               }
               else
               {
                  res["mcTitle"].gotoAndStop(2);
               }
            }
            NumberUtil.instance.setArtNum(res["mcMaxZDL"],_loc6_);
            res["txtPetName"].text = _loc5_.orgName;
            DisplayUtil.clearContainer(res["spPetContainer"]);
            var _loc7_:IPetIcon = ServiceContainer.getService(IPetIcon) as IPetIcon;
            var _loc8_:PetIconContainer = _loc7_.getPetIcon(_loc5_.raceId,PetIconType.LARGE,350);
            _loc8_.scaleX = petScale;
            _loc8_.scaleY = petScale;
            res["spPetContainer"].addChild(_loc8_);
            _loc3_.addPetDetails(res["spPetDetails"],raceId);
            res["spPetDetails"]["petSkills"].scaleX = res["spPetDetails"]["petSkills"].scaleY = skillScale;
         });
      }
      
      public static function show(param1:Sprite, param2:int, param3:int, param4:Function, param5:int = 5000, param6:int = 0, param7:Number = 1, param8:Number = 0.9, param9:Function = null) : void
      {
         var clickHelper:ClickHelper;
         var eventBinder:EventBinder = null;
         var close:Function = null;
         var share:Function = null;
         var onSuccess:Function = null;
         var onFail:Function = null;
         var btnShare:SimpleButton = null;
         var res:Sprite = param1;
         var raceId:int = param2;
         var rank:int = param3;
         var callback:Function = param4;
         var maxRank:int = param5;
         var alignType:int = param6;
         var petScale:Number = param7;
         var skillScale:Number = param8;
         var customShare:Function = param9;
         close = function():void
         {
            if(res.parent == null)
            {
               return;
            }
            eventBinder.unBindAll();
            ModalDialogManager.getInstance().removeModalDialog(res);
            if(callback.length > 0)
            {
               callback(true);
            }
            else
            {
               callback();
            }
         };
         share = function():void
         {
            if(customShare == null)
            {
               defaultShare();
            }
            else
            {
               InteractUtil.applyCallback(customShare);
            }
         };
         var defaultShare:Function = function():void
         {
            var _loc1_:int = Math.random() * SHARE_WORD.length;
            var _loc2_:String = SHARE_WORD[_loc1_];
            var _loc3_:IPetDictionaryDataService = ServiceContainer.getService(IPetDictionaryDataService);
            var _loc4_:PetDictionaryDataItem = _loc3_.getDataItemByRaceId(raceId);
            _loc2_ = _loc2_.replace("#petName#",_loc4_.orgName);
            var _loc5_:int = RegionInfo.isChinaTaiwan ? int(ShareType.FACEBOOK) : int(ShareType.Q_ZONE);
            ShareUtil.uploadPictureAndShare(getBitMaps().bitmapData,_loc5_,_loc2_,"",_loc2_,onSuccess,onFail);
         };
         onSuccess = function(param1:Object):void
         {
         };
         onFail = function():void
         {
            NewDialog.showFailMessage("分享失败！");
         };
         var getBitMaps:Function = function():Bitmap
         {
            var _loc1_:Number = Number(res["mcPieces"].x);
            var _loc2_:Number = Number(res["mcPieces"].y);
            if(res["mcPieces"])
            {
               res["mcPieces"].visible = false;
               res["mcPieces"].x = 480;
               res["mcPieces"].y = 280;
            }
            var _loc3_:Number = RegionInfo.isChinaTaiwan ? Number(LoaderContainer.stageWidth) : res.getBounds(LoaderContainer.instance.stage).width;
            var _loc4_:Number = RegionInfo.isChinaTaiwan ? Number(LoaderContainer.stageHeight) : res.getBounds(LoaderContainer.instance.stage).height;
            var _loc5_:Rectangle = new Rectangle(0,0,_loc3_,_loc4_);
            var _loc6_:BitmapData = new BitmapData(_loc3_,_loc4_,true,0);
            var _loc7_:Matrix = new Matrix();
            if(RegionInfo.isChinaInland)
            {
               _loc7_.tx = -res.getBounds(LoaderContainer.instance.stage).left;
               _loc7_.ty = -res.getBounds(LoaderContainer.instance.stage).top;
            }
            var _loc8_:IBitmapDrawable = RegionInfo.isChinaTaiwan ? LoaderContainer.instance.stage : res;
            _loc6_.draw(_loc8_,_loc7_,null,null,_loc5_);
            var _loc9_:Bitmap = new Bitmap(_loc6_);
            if(res["mcPieces"])
            {
               res["mcPieces"].visible = true;
               res["mcPieces"].x = _loc1_;
               res["mcPieces"].y = _loc2_;
            }
            return _loc9_;
         };
         setRes(res,raceId,rank,maxRank,petScale,skillScale);
         clickHelper = new ClickHelper(res);
         eventBinder = new EventBinder();
         clickHelper.regClickFunc("btnClose",close);
         clickHelper.regClickFunc("btnOk",close);
         clickHelper.regClickFunc("btnShare",share);
         if(Boolean(RegionInfo.isChinaTaiwan) && JsProxy.getValue("getQS","","discuss") == "off")
         {
            btnShare = res["btnShare"];
            if(btnShare)
            {
               btnShare.visible = false;
            }
         }
         eventBinder.bind(res,Event.REMOVED_FROM_STAGE,function(param1:Event):*
         {
            eventBinder.unBindAll();
            if(callback != null)
            {
               if(callback.length > 0)
               {
                  callback(false);
               }
               else
               {
                  callback();
               }
            }
         });
         ModalDialogManager.getInstance().addModalDialog(res,alignType);
      }
   }
}

