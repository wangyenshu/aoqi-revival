// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py, as a stub (its code needs what the 2014 client lacks).
package mmo.material.openablepackage
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import flash.utils.getDefinitionByName;
   import mmo.common.helper.ActUtil;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.material.AbstractMaterialService;
   import mmo.interfaces.material.IGetMaterialDataService;
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.MaterialViewContainer;
   import mmo.interfaces.material.UserMaterial;
   import mmo.interfaces.material.openablepackage.IOpenablePackageService;
   import mmo.interfaces.material.openablepackage.OpenablePackage;
   import mmo.interfaces.material.openablepackage.UserOpenablePackage;
   import mmo.play.dialog.InteractUtil;

   public class OpenablePackageService extends AbstractMaterialService implements IOpenablePackageService
   {
      public function OpenablePackageService()
      {
         super();
      }
      override public function init() : void
      {
         
      }
      override public function getMaterialById(param1:int) : Material
      {
         return null;
      }
      override public function getMaterialsMap() : Object
      {
         return null;
      }
      public function showOpenablePackagePreview(param1:OpenablePackage) : void
      {
         
      }
      public function showUseOpenablePackagePanel(param1:UserOpenablePackage) : void
      {
         
      }
      public function getPackageById(param1:int) : OpenablePackage
      {
         return null;
      }
      public function getMyPackageById(param1:int) : UserOpenablePackage
      {
         return null;
      }
      public function getPackageItemInfo(param1:int, param2:Function = null) : void
      {
         
      }
      public function useSelectPackage(param1:int, param2:String, param3:Function = null) : void
      {
         
      }
      public function useRandomPackage(param1:int, param2:int, param3:Function = null) : void
      {
         
      }
      override public function get materialType() : int
      {
         return 0;
      }
      override public function getNewUserMaterial(param1:int, param2:int, param3:int) : UserMaterial
      {
         return null;
      }
      override public function getView(param1:int, param2:int = 0, param3:int = 0, param4:Boolean = true, param5:ApplicationDomain = null) : MaterialViewContainer
      {
         return null;
      }
      override public function getView2D(param1:int, param2:Function, param3:*, param4:ApplicationDomain) : DisplayObject
      {
         return null;
      }
      override public function setView(param1:Sprite, param2:int, param3:ApplicationDomain = null, param4:Object = null) : void
      {
         
      }
   }
}
