// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.shoot
{
   import flash.display.Sprite;
   import mmo.interfaces.IInitService;
   import mmo.interfaces.shoot.data.TargetInfo;
   import mmo.interfaces.shoot.handler.IShootTargetHandler;
   
   public interface IShootService extends IInitService
   {
      
      function set shootable(param1:Boolean) : void;
      
      function get shootable() : Boolean;
      
      function registerTarget(param1:IShootTargetHandler) : void;
      
      function registerDefaultTarget(param1:TargetInfo) : void;
      
      function removeTarget(param1:int, param2:String) : void;
      
      function clearTarget() : void;
      
      function shootReady(param1:int) : void;
      
      function get isReady() : Boolean;
      
      function unReady() : void;
      
      function shoot(param1:TargetInfo) : void;
      
      function getShootButton() : Sprite;
      
      function setReplaceEffectById(param1:int) : void;
      
      function setIsImmuneFromEffect(param1:Boolean) : void;
   }
}

