// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.login
{
   import mmo.interfaces.IService;
   
   public interface IActivateService extends IService
   {
      
      function startActivate() : void;
      
      function afterActivateName(param1:Function) : void;
   }
}

