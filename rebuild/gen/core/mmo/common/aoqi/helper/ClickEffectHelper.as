// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.helper
{
   import mmo.common.ProgressFullSprite;
   import mmo.common.helper.ActUtil;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.interfaces.IService;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.commonhud.ICommonHud;
   import mmo.interfaces.newactivity.INewActivityService;
   import mmo.interfaces.pet.data.IPetDataService;
   import mmo.play.dialog.InteractUtil;
   
   public class ClickEffectHelper
   {
      
      private static const NAME_TO_FUN:Object = {
         "btnArrow":ClickEffectHelper.onArrow,
         "btnService":ClickEffectHelper.onGetService,
         "btnGetService":ClickEffectHelper.onGetService,
         "btnCEvent":ClickEffectHelper.onDispatchCommonEvent,
         "btnScene":ClickEffectHelper.onScene,
         "btnJumpScene":ClickEffectHelper.onScene,
         "btnNewAct":ClickEffectHelper.onNewAct,
         "btnPetInfo":ClickEffectHelper.onPetInfo,
         "btnChallengeStrategies":ClickEffectHelper.onChallengeStrategies,
         "btnHud":ClickEffectHelper.onHud
      };
      
      public function ClickEffectHelper()
      {
         super();
      }
      
      public static function canHandle(param1:String) : Boolean
      {
         return getFun(param1) != null;
      }
      
      public static function doAuto(param1:String) : void
      {
         var _loc2_:Function = getFun(param1);
         if(_loc2_ == null)
         {
            throw new Error("Invalid buttonName: " + param1);
         }
         _loc2_(param1);
      }
      
      public static function onHud(param1:String) : void
      {
         var _loc2_:ICommonHud = ServiceContainer.getService(ICommonHud);
         var _loc3_:Array = parseClickArg(param1);
         var _loc4_:Array = _loc3_.concat().splice(1);
         _loc2_.showHudPanel(_loc4_.join("_"));
      }
      
      public static function onArrow(param1:String) : void
      {
         InteractUtil.addGuideArrowByKey(param1.split("_")[1]);
      }
      
      public static function onGetService(param1:String) : void
      {
         var serviceName:String;
         var argArray:Array = null;
         var functionName:String = null;
         var targetName:String = param1;
         argArray = parseClickArg(targetName);
         argArray.shift();
         serviceName = argArray.shift();
         functionName = argArray.shift();
         ProgressFullSprite.show();
         ServiceContainer.tryGetService(serviceName,function(param1:IService, param2:Object):void
         {
            ProgressFullSprite.close();
            var _loc3_:Function = param1[functionName] as Function;
            _loc3_.apply(null,argArray);
         });
      }
      
      public static function onDispatchCommonEvent(param1:String) : void
      {
         InteractUtil.dispatchCommonEvent(param1);
      }
      
      public static function onScene(param1:String) : void
      {
         InteractUtil.jumpScene(param1.split("_")[1]);
      }
      
      public static function onNewAct(param1:String) : void
      {
         var _loc2_:Array = parseClickArg(param1);
         var _loc3_:INewActivityService = ServiceContainer.getService(INewActivityService);
         var _loc4_:Array = _loc2_.concat().splice(2);
         _loc3_.loadAndInitNormalActivity(_loc2_[1],_loc4_.join("_"));
      }
      
      public static function onPetInfo(param1:String) : void
      {
         var _loc2_:Array = parseClickArg(param1);
         if(_loc2_.length < 2)
         {
            return;
         }
         var _loc3_:IPetDataService = ServiceContainer.getService(IPetDataService);
         _loc3_.showPetInfoPanelByRaceId(parseInt(_loc2_[1]));
      }
      
      public static function onChallengeStrategies(param1:String) : void
      {
         var _loc2_:Array = parseClickArg(param1);
         var _loc3_:int = parseInt(_loc2_[1]);
         if(_loc3_ <= 0)
         {
            return;
         }
         ActUtil.showChallengeStrategiesPanel(_loc3_);
      }
      
      public static function onShowSkinEffect(param1:String) : void
      {
         var _loc2_:Array = parseClickArg(param1);
         var _loc3_:int = parseInt(_loc2_[1]);
         if(_loc3_ <= 0)
         {
            return;
         }
         ActUtil.showSkinEffect(_loc3_);
      }
      
      private static function getFun(param1:String) : Function
      {
         var _loc2_:String = null;
         for(_loc2_ in NAME_TO_FUN)
         {
            if(param1.indexOf(_loc2_) == 0)
            {
               return NAME_TO_FUN[_loc2_];
            }
         }
         return null;
      }
      
      private static function parseClickArg(param1:String) : Array
      {
         if(param1.indexOf("_clearAll") != -1)
         {
            ModalDialogManager.getInstance().clearAll();
            param1 = param1.replace("_clearAll","");
         }
         return param1.split("_");
      }
   }
}

