// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.openablepackage
{
   import mmo.interfaces.material.IMaterialService;
   
   public interface IOpenablePackageService extends IMaterialService
   {
      
      function showUseOpenablePackagePanel(param1:UserOpenablePackage) : void;
      
      function showOpenablePackagePreview(param1:OpenablePackage) : void;
      
      function getPackageById(param1:int) : OpenablePackage;
      
      function getMyPackageById(param1:int) : UserOpenablePackage;
      
      function getPackageItemInfo(param1:int, param2:Function = null) : void;
      
      function useRandomPackage(param1:int, param2:int, param3:Function = null) : void;
      
      function useSelectPackage(param1:int, param2:String, param3:Function = null) : void;
   }
}

