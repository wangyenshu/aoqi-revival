// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.quannengpk
{
   import mmo.interfaces.IInitService;
   
   public interface IQuannengPkService extends IInitService
   {
      
      function showMatchPkMainPanel() : void;
      
      function raiseInvitedPk(param1:String, param2:String, param3:int = 1) : void;
      
      function showCommonTips(param1:int, param2:Function = null) : void;
   }
}

