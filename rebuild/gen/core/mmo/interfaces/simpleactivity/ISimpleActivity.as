// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.simpleactivity
{
   import mmo.interfaces.IService;
   
   public interface ISimpleActivity extends IService
   {
      
      function act(param1:int, param2:int, param3:Object, param4:Function = null) : void;
      
      function getDataByPropName(param1:int, param2:String) : *;
   }
}

