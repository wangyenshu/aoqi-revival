// LATER: decompiled from the live newactivity/newactivityservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.newactivity.uitl
{
   import flash.system.ApplicationDomain;
   import mmo.common.InstanceUtil;
   import mmo.common.ProgressFullSprite;
   import mmo.common.loader.LoadResUtil;
   import mmo.common.user.FamilyInfo;
   import mmo.common.user.UserInfo;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.configureformation.IConfigureFormation;
   import mmo.interfaces.family.IFamilyService;
   import mmo.interfaces.farm.IFarmService;
   import mmo.interfaces.newactivity.NewActivityBase;
   import mmo.interfaces.newactivity.NewActivityConfigInfo;
   import mmo.interfaces.newactivity.NewActivityParamsKey;
   import mmo.interfaces.petpark.IPetParkService;
   import mmo.loader.scheduler.ResPriority;
   import mmo.loader.scheduler.ResScheduler;
   import mmo.play.globalfunctions.forSvc;
   import mmo.play.scene.SceneManager;
   
   public class NewActivityUtil
   {
      
      public function NewActivityUtil()
      {
         super();
      }
      
      public static function loadSceneBySceneName(param1:String) : void
      {
         var familyService:IFamilyService = null;
         var petparkservice:IPetParkService = null;
         var sceneName:String = param1;
         if(sceneName == "farm")
         {
            ProgressFullSprite.show();
            ServiceContainer.instance.tryGetService(IFarmService,function onGetService(param1:IFarmService, param2:Object):void
            {
               ProgressFullSprite.close();
               param1.enterFarm(UserInfo.userName);
            });
         }
         else if(sceneName == "family")
         {
            familyService = ServiceContainer.getService(IFamilyService);
            if(!familyService.hasJoinedFamily)
            {
               familyService.showJoinFamily();
            }
            else
            {
               familyService.enterFamilyScene(FamilyInfo.familyId,FamilyInfo.familyName,FamilyInfo.level);
            }
         }
         else if(sceneName == "petparkscene")
         {
            petparkservice = ServiceContainer.getService(IPetParkService) as IPetParkService;
            petparkservice.enterPetPark();
         }
         else
         {
            SceneManager.getInstance().loadScene(sceneName);
         }
      }
      
      public static function downloadResWithLock(param1:String, param2:String, param3:ApplicationDomain, param4:Function) : void
      {
         var file:String = param1;
         var cls:String = param2;
         var domain:ApplicationDomain = param3;
         var callback:Function = param4;
         if(domain == null)
         {
            return;
         }
         LoadResUtil.getResInDomian(file,cls,function(param1:*):void
         {
            callback.apply(null,[param1]);
         },domain);
      }
      
      public static function downloadResWithOutLock(param1:String, param2:String, param3:ApplicationDomain, param4:Function) : void
      {
         var res:* = undefined;
         var onGetRes:Function = null;
         var file:String = param1;
         var cls:String = param2;
         var domain:ApplicationDomain = param3;
         var callback:Function = param4;
         onGetRes = function(param1:*):void
         {
            res = InstanceUtil.getInstance(cls,domain);
            callback.apply(null,[res]);
         };
         if(domain != null)
         {
            res = InstanceUtil.getInstance(cls,domain);
            if(res != null)
            {
               callback.apply(null,[res]);
               return;
            }
         }
         ResScheduler.getResource(file,onGetRes,"",null,null,ResPriority.NORMAL,true,domain);
      }
      
      public static function getCurrentSceneName() : String
      {
         return SceneManager.getInstance().loadedSceneInfo.sceneName;
      }
      
      public static function initActivity(param1:NewActivityConfigInfo, param2:NewActivityBase, param3:Object = null) : void
      {
         var activityConfigInfo:NewActivityConfigInfo = param1;
         var activity:NewActivityBase = param2;
         var params:Object = param3;
         if(Boolean(activityConfigInfo.hookConfigureFormation) && params == NewActivityParamsKey.SHOW_MAIN_PANEL)
         {
            forSvc(IConfigureFormation,function():*
            {
               activity.initActivity(params);
            });
            return;
         }
         activity.initActivity(params);
      }
   }
}

