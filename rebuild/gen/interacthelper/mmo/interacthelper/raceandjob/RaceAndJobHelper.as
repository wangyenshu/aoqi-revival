// LATER: decompiled from the live interact/interacthelper (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.interacthelper.raceandjob
{
   import flash.display.FrameLabel;
   import flash.display.MovieClip;
   import flash.system.ApplicationDomain;
   import mmo.common.InstanceUtil;
   import mmo.common.utils.tips.TipsManager;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   import mmo.interfaces.pet.data.PetJob;
   import mmo.loader.scheduler.ResScheduler;
   
   public class RaceAndJobHelper
   {
      
      public function RaceAndJobHelper()
      {
         super();
      }
      
      public static function setRaceAndJob(param1:int, param2:MovieClip, param3:MovieClip) : void
      {
         var dictionary:IPetDictionaryDataService;
         var data:PetDictionaryDataItem = null;
         var jobs:Array = null;
         var jobTipCls:String = null;
         var raceId:int = param1;
         var mcRaceType:MovieClip = param2;
         var mcJobType:MovieClip = param3;
         TipsManager.getInstance().removeTips(mcRaceType);
         TipsManager.getInstance().removeTips(mcJobType);
         dictionary = ServiceContainer.getService(IPetDictionaryDataService);
         data = dictionary.getDataItemByRaceId(raceId);
         PetDictionaryDataItem.handleMcRaceType(mcRaceType,[data.attribute1,data.attribute2]);
         PetDictionaryDataItem.handleMcJobTypeByDataItem(mcJobType,data);
         jobs = data.jobs;
         jobTipCls = "mmo.interacthelper.JobTips_res";
         if(data.job2 > 0)
         {
            jobTipCls = "mmo.interacthelper.MutilJobTips_res";
         }
         ResScheduler.getResource("interact/raceandjob_res",function(param1:MovieClip):void
         {
            var _loc2_:MovieClip = null;
            var _loc3_:Boolean = false;
            var _loc4_:String = null;
            var _loc5_:int = 0;
            var _loc6_:int = 0;
            param1.gotoAndStop(PetDictionaryDataItem.getMainAttribute([data.attribute1,data.attribute2]));
            if(mcRaceType != null)
            {
               TipsManager.getInstance().addCustomTips(mcRaceType,param1);
            }
            if(mcJobType != null)
            {
               _loc2_ = InstanceUtil.getInstance(jobTipCls,ApplicationDomain.currentDomain);
               _loc3_ = false;
               _loc5_ = 0;
               while(_loc5_ < jobs.length)
               {
                  if(_loc2_["mcJob" + _loc5_])
                  {
                     _loc2_["mcJob" + _loc5_].gotoAndStop(1);
                     _loc2_["mcJob" + _loc5_].visible = false;
                     _loc4_ = data.job2 > 0 ? PetJob.valueOfId(jobs[_loc5_]).nameS : "i" + jobs[_loc5_];
                     if(hasJobFrame(_loc2_["mcJob" + _loc5_],_loc4_))
                     {
                        _loc2_["mcJob" + _loc5_].gotoAndStop(_loc4_);
                        _loc2_["mcJob" + _loc5_].visible = true;
                        _loc3_ = true;
                     }
                  }
                  _loc5_++;
               }
               if(_loc2_["mcFinal"])
               {
                  _loc2_["mcFinal"].visible = false;
                  _loc2_["mcFinal"].gotoAndStop(1);
                  if(data.job2 > 0)
                  {
                     _loc6_ = getFrame(_loc2_["mcFinal"],jobs);
                     if(_loc6_ > 0)
                     {
                        _loc2_["mcFinal"].visible = true;
                        _loc2_["mcFinal"].gotoAndStop(_loc6_);
                     }
                  }
               }
               if(_loc2_["mcJobSecondary"])
               {
                  if(data.secondaryJob > 0)
                  {
                     _loc2_["mcJobSecondary"].visible = true;
                     if(hasJobFrame(_loc2_["mcJobSecondary"],"i" + data.secondaryJob))
                     {
                        _loc2_["mcJobSecondary"].gotoAndStop("i" + data.secondaryJob);
                        _loc2_["mcJobSecondary"].visible = true;
                     }
                  }
                  else
                  {
                     _loc2_["mcJobSecondary"].visible = false;
                     _loc2_["mcJobSecondary"].gotoAndStop(1);
                  }
               }
               if(_loc3_)
               {
                  TipsManager.getInstance().addCustomTips(mcJobType,_loc2_);
               }
               else
               {
                  TipsManager.getInstance().addTips(mcJobType,PetDictionaryDataItem.getJobDescById(data.job));
               }
            }
         },"mmo.interacthelper.RestraintTips_res");
      }
      
      private static function getFrame(param1:MovieClip, param2:Array) : int
      {
         var f:FrameLabel = null;
         var frameName:String = null;
         var tmp:Array = null;
         var match:Boolean = false;
         var str:String = null;
         var mc:MovieClip = param1;
         var jobs:Array = param2;
         var arr:Array = mc.currentLabels;
         var jobsNames:Array = jobs.map(function(param1:int, ... rest):String
         {
            return PetJob.valueOfId(param1).nameS;
         });
         var i:int = 0;
         while(i < arr.length)
         {
            f = arr[i];
            if(f.name.indexOf("j") == 0)
            {
               frameName = f.name.substr(1);
               tmp = frameName.split("_");
               if(tmp.length == jobsNames.length)
               {
                  match = true;
                  for each(str in jobsNames)
                  {
                     if(tmp.indexOf(str) < 0)
                     {
                        match = false;
                        break;
                     }
                  }
                  if(match)
                  {
                     return f.frame;
                  }
               }
            }
            i++;
         }
         return 0;
      }
      
      private static function hasJobFrame(param1:MovieClip, param2:String) : Boolean
      {
         var _loc4_:int = 0;
         var _loc5_:FrameLabel = null;
         var _loc3_:Array = param1.currentLabels;
         _loc4_ = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc5_ = _loc3_[_loc4_];
            if(_loc5_.name == param2)
            {
               return true;
            }
            _loc4_++;
         }
         return false;
      }
   }
}

