// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.farm
{
   import mmo.interfaces.IService;
   
   public interface IFarmService extends IService
   {
      
      function enterFarm(param1:String = null) : void;
      
      function get farmInfo() : FarmInfo;
      
      function get isMyFarm() : Boolean;
      
      function set interacts(param1:Array) : void;
      
      function get interacts() : Array;
      
      function interactsInitData() : void;
      
      function interactsOnSceneInit() : void;
      
      function interactsOnSceneDispose() : void;
   }
}

