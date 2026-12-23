// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.activity.fightbaobao
{
   import mmo.interfaces.IInitService;
   
   public interface IBaoBaoFollow extends IInitService
   {
      
      function get selectPet() : int;
      
      function get curStep() : int;
      
      function get isFollowing() : Boolean;
      
      function get isTired() : Boolean;
      
      function get trainScene() : String;
      
      function getStepConfig() : Object;
      
      function getCDTime() : Number;
      
      function hasPet(param1:int) : Boolean;
      
      function finishStep(param1:Function, param2:*) : void;
      
      function followBaoBao(param1:int) : void;
      
      function unfollowBaoBao() : void;
      
      function clearCDByDiamond(param1:Function, param2:*) : void;
   }
}

