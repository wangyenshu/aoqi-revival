// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.configureformation
{
   import flash.display.Sprite;
   import mmo.interfaces.IDownloadInitService;
   
   public interface IConfigureFormation extends IDownloadInitService
   {
      
      function addFormationByTeamId(param1:Sprite, param2:ConfigureFormationParams) : void;
      
      function getFormationObjByTeamId(param1:int) : Object;
      
      function getFormationSpeedByTeamId(param1:int) : int;
      
      function getFormationSpeed(param1:Object) : int;
      
      function findPetSimple(param1:int) : Object;
      
      function findPet(param1:String) : Object;
      
      function findBossHp(param1:String) : Number;
      
      function getFormationObjWithStrengthen(param1:int) : Object;
      
      function setFormationObjWithStrengthen(param1:int, param2:Object) : void;
   }
}

