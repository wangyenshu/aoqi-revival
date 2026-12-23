// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import mmo.interfaces.IInitService;
   import mmo.interfaces.changeable.IChangeableCollection;
   
   public interface IMaterialService extends IInitService, IChangeableCollection
   {
      
      function get materialType() : int;
      
      function getMaterialById(param1:int) : Material;
      
      function getMaterialsMap() : Object;
      
      function getMyMaterialById(param1:int) : UserMaterial;
      
      function getMyMaterials() : Array;
      
      function getNewUserMaterial(param1:int, param2:int, param3:int) : UserMaterial;
      
      function hasMaterial(param1:int) : Boolean;
      
      function useMaterial(param1:int, param2:int, param3:Array) : void;
      
      function getView(param1:int, param2:int = 0, param3:int = 0, param4:Boolean = true, param5:ApplicationDomain = null) : MaterialViewContainer;
      
      function getView2D(param1:int, param2:Function, param3:*, param4:ApplicationDomain) : DisplayObject;
      
      function setView(param1:Sprite, param2:int, param3:ApplicationDomain = null, param4:Object = null) : void;
   }
}

