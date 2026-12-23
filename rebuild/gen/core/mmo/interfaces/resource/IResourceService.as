// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.resource
{
   import mmo.interfaces.IDispose;
   import mmo.interfaces.IService;
   
   public interface IResourceService extends IService, IDispose
   {
      
      function init() : void;
      
      function onSceneInited() : void;
   }
}

