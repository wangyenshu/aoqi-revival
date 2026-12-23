// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.newactivity
{
   import mmo.interfaces.IInitService;
   import mmo.loader.CompactDomain;
   
   public interface INewActivityService extends IInitService
   {
      
      function checkHaveSceneEtKey(param1:String) : Boolean;
      
      function addArrowByKey(param1:String) : Boolean;
      
      function loadAndInitNormalActivity(param1:String, param2:Object = null, param3:Boolean = false) : void;
      
      function setActivityData(param1:String, param2:Object) : void;
      
      function getActivityData(param1:String) : Object;
      
      function getActivity(param1:String) : NewActivityBase;
      
      function hasActivityConfig(param1:String) : Boolean;
      
      function getActivityConfig(param1:String) : NewActivityConfigInfo;
      
      function setActOnlineState(param1:String, param2:Boolean) : void;
      
      function addSceneObject(param1:String, param2:INewActivitySceneObjectLoadedHandler = null) : void;
      
      function removeSceneObject(param1:String) : void;
      
      function sendNotification(param1:String, param2:String, param3:Object = null) : void;
      
      function loadActInContainer(param1:*, param2:String, param3:Object = null, param4:String = null, param5:Boolean = false) : void;
      
      function loadTabActiviyToContainer(param1:*, param2:String, param3:Object = null, param4:CompactDomain = null, param5:Boolean = false) : void;
      
      function getCurrentVersion() : String;
      
      function checkActivityIsBlocked(param1:String) : Boolean;
      
      function getBlockedActivityDesc(param1:String) : String;
   }
}

