// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.component.tab
{
   import mmo.common.redpoint.RedPointManager;
   import mmo.common.shareobject.LocalStore;
   import mmo.common.shareobject.OnceKeyUtil;
   import mmo.common.user.UserInfo;
   import mmo.interfaces.newactivity.INewActivityService;
   import mmo.interfaces.survey.ISurvey;
   import mmo.play.globalfunctions.forSvc;
   
   public class AQTabHandleContent
   {
      
      private var REMEMBER_LOCAL_KEY:String = "remember_";
      
      private var CLICK_ONCE_LOCAL_KEY:String = "once_click_";
      
      private var _tabDefines:Vector.<AQTabDefine>;
      
      public function AQTabHandleContent(param1:Array, param2:String)
      {
         var tabArray:Array = param1;
         var frameContainerClsName:String = param2;
         super();
         this._tabDefines = new Vector.<AQTabDefine>();
         tabArray.forEach(function(param1:Object, ... rest):*
         {
            _tabDefines.push(AQTabDefine.buildTabDefine(param1));
         });
         this.checkTabDefines();
         this.REMEMBER_LOCAL_KEY += frameContainerClsName;
         this.CLICK_ONCE_LOCAL_KEY += frameContainerClsName;
      }
      
      private function checkTabDefines() : void
      {
         var i:int;
         var j:int = 0;
         var matchResults:Vector.<AQTabDefine> = this._tabDefines.filter(function(param1:AQTabDefine, ... rest):*
         {
            return param1.id < 0;
         });
         if(matchResults.length > 0)
         {
            throw new Error("AQTabDefine:id>=0,but now id=" + matchResults[0].id);
         }
         i = 0;
         loop0:
         while(i < this._tabDefines.length)
         {
            j = 0;
            while(true)
            {
               if(j >= this._tabDefines.length)
               {
                  i++;
                  continue loop0;
               }
               if(i != j)
               {
                  if(this._tabDefines[i].id == this._tabDefines[j].id)
                  {
                     break;
                  }
               }
               j++;
            }
            throw new Error("AQConstructTabsParams:id cannot be repeated in tabArray, but repeated id:" + this._tabDefines[i].id);
         }
      }
      
      public function valueOf(param1:int) : AQTabDefine
      {
         var tabId:int = param1;
         var matchResults:Vector.<AQTabDefine> = this._tabDefines.filter(function(param1:AQTabDefine, ... rest):*
         {
            return param1.id == tabId;
         });
         if(matchResults.length == 0)
         {
            return null;
         }
         return matchResults[0];
      }
      
      public function getOnlineAQTabDefine() : Vector.<AQTabDefine>
      {
         return this._tabDefines.filter(function(param1:AQTabDefine, ... rest):*
         {
            return param1.isOnline;
         });
      }
      
      public function getshowingAQTabDefine(param1:Boolean = false) : Vector.<AQTabDefine>
      {
         var newActSvc:INewActivityService = null;
         var includingOff:Boolean = param1;
         newActSvc = forSvc(INewActivityService);
         return this._tabDefines.map(function(param1:AQTabDefine, ... rest):AQTabDefine
         {
            if(!newActSvc.checkActivityIsBlocked(param1.actName))
            {
               return param1;
            }
            return AQTabDefine.buildTabDefine({
               "id":param1.id,
               "isOnline":false,
               "isComingSoon":true,
               "comingSoonTips":newActSvc.getBlockedActivityDesc(param1.actName)
            });
         }).filter(function(param1:AQTabDefine, ... rest):*
         {
            return param1.isOnline || param1.isComingSoon || includingOff;
         });
      }
      
      public function getArrayIndexByTabId(param1:Vector.<AQTabDefine>, param2:int) : int
      {
         var _loc3_:int = 0;
         while(_loc3_ < param1.length)
         {
            if(param1[_loc3_].id == param2)
            {
               return _loc3_;
            }
            _loc3_++;
         }
         return -1;
      }
      
      public function setRememberTabId(param1:int) : void
      {
         LocalStore.setValue(this.REMEMBER_LOCAL_KEY,param1.toString(),UserInfo.userName);
      }
      
      public function getRememberTabId() : int
      {
         if(LocalStore.getValue(this.REMEMBER_LOCAL_KEY,UserInfo.userName) != null)
         {
            return parseInt(LocalStore.getValue(this.REMEMBER_LOCAL_KEY,UserInfo.userName).toString());
         }
         return -1;
      }
      
      public function getSelectedTabId(param1:int = -1) : int
      {
         var _loc2_:* = undefined;
         if(param1 == -1)
         {
            _loc2_ = this.getRememberTabId();
            if(_loc2_ == -1)
            {
               return this.getFirstOnlineTabId();
            }
            if(this.valueOf(_loc2_) == null || !this.valueOf(_loc2_).isOnline)
            {
               return this.getFirstOnlineTabId();
            }
            return _loc2_;
         }
         if(this.valueOf(param1) == null || !this.valueOf(param1).isOnline)
         {
            return this.getFirstOnlineTabId();
         }
         return param1;
      }
      
      private function getFirstOnlineTabId() : int
      {
         var _loc1_:int = 0;
         while(_loc1_ < this._tabDefines.length)
         {
            if(this._tabDefines[_loc1_].isOnline)
            {
               return this._tabDefines[_loc1_].id;
            }
            _loc1_++;
         }
         return this._tabDefines[0].id;
      }
      
      public function setOnceClickDone(param1:int) : void
      {
         var _loc2_:String = this.valueOf(param1).redPointKeyForClickOnce;
         if(!OnceKeyUtil.getKey(this.CLICK_ONCE_LOCAL_KEY + param1 + _loc2_,false))
         {
            OnceKeyUtil.setKeyDone(this.CLICK_ONCE_LOCAL_KEY + param1 + _loc2_,true);
         }
      }
      
      private function getOnceClickDone(param1:int) : Boolean
      {
         var _loc2_:String = this.valueOf(param1).redPointKeyForClickOnce;
         return OnceKeyUtil.getKey(this.CLICK_ONCE_LOCAL_KEY + param1 + _loc2_,false);
      }
      
      public function getIsTabRed(param1:int) : Boolean
      {
         var _loc3_:Boolean = false;
         var _loc2_:AQTabDefine = this.valueOf(param1);
         if(Boolean(_loc2_) && Boolean(_loc2_.redPointConfigNode))
         {
            _loc3_ = RedPointManager.instance.getRedState(_loc2_.redPointConfigNode);
            return !this.getOnceClickDone(param1) || _loc3_;
         }
         return !this.getOnceClickDone(param1);
      }
      
      public function sendSurvey(param1:AQTabDefine) : void
      {
         var surveyId:int = 0;
         var tabDefine:AQTabDefine = param1;
         surveyId = tabDefine.surveyId;
         if(surveyId == -1)
         {
            if(tabDefine.actNameFull != null && tabDefine.actParams != null && tabDefine.actParams.hasOwnProperty("action"))
            {
               surveyId = int((forSvc(INewActivityService) as INewActivityService).getActivityConfig(tabDefine.actNameFull).surveyId);
            }
         }
         if(surveyId != -1)
         {
            forSvc(ISurvey,function(param1:ISurvey):*
            {
               param1.sendStatisticsInTwoMin(surveyId);
            });
         }
      }
   }
}

