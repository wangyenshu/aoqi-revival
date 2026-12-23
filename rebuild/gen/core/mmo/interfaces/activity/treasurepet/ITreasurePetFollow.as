// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.activity.treasurepet
{
   import mmo.interfaces.IInitService;
   
   public interface ITreasurePetFollow extends IInitService
   {
      
      function get hasDone() : Boolean;
      
      function get curStep() : int;
      
      function get isFollowing() : Boolean;
      
      function get isTired() : Boolean;
      
      function getStepConfig() : Object;
      
      function getCDTime() : Number;
      
      function finishStep(param1:Function, param2:*) : void;
      
      function followBaoBao() : void;
      
      function unfollowBaoBao() : void;
      
      function clearCDByDiamond(param1:Function, param2:*) : void;
      
      function initExt() : void;
   }
}

