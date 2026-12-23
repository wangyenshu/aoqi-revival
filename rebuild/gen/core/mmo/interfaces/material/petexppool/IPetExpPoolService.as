// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.petexppool
{
   import mmo.interfaces.material.IMaterialService;
   
   public interface IPetExpPoolService extends IMaterialService
   {
      
      function switchExp(param1:String, param2:Function) : void;
      
      function levelUp(param1:int, param2:String, param3:Function) : void;
      
      function getInfo(param1:Function = null) : void;
      
      function getMyExp() : Number;
      
      function useExp(param1:Number) : void;
   }
}

