// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.fb
{
   import flash.display.DisplayObject;
   import mmo.interfaces.IInitService;
   
   public interface IFbService extends IInitService
   {
      
      function joinFb(param1:int, param2:String, param3:int, param4:Object) : void;
      
      function leaveFb(param1:Object) : void;
      
      function get currentFbId() : int;
      
      function get currentFbLevel() : int;
      
      function get currentFbName() : String;
      
      function get isInFb() : Boolean;
      
      function addCurrentWildPets(param1:Array) : void;
      
      function registerCondition(param1:int, param2:Object) : IClearCondition;
      
      function removeCondition(param1:IClearCondition) : void;
      
      function tryGetCaseAtCurrentScene(param1:Object) : void;
      
      function tryFinFb(param1:Object) : void;
      
      function beginCounting() : void;
      
      function endCounting() : void;
      
      function tryGetbestPraise(param1:int) : void;
      
      function healHpAndPP(param1:Object) : void;
      
      function addFollower(param1:int) : DisplayObject;
   }
}

