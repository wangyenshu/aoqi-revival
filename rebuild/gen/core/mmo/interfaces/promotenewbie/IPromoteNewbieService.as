// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.promotenewbie
{
   import mmo.interfaces.IService;
   
   public interface IPromoteNewbieService extends IService
   {
      
      function getInfo(param1:Function) : void;
      
      function isFinished() : Boolean;
      
      function loadScene() : void;
      
      function get isUsed() : Boolean;
      
      function initTask() : void;
   }
}

