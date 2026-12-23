// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.anticheat
{
   import mmo.interfaces.IInitService;
   
   public interface IAntiCheatService extends IInitService
   {
      
      function addAntiCheatAction(param1:String, param2:Function, param3:Object = null) : void;
   }
}

