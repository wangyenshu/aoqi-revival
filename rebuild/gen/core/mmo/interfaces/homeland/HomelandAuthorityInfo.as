// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.homeland
{
   public class HomelandAuthorityInfo
   {
      
      private static const AUTHORITY_CONFIG:Vector.<HomelandAuthorityInfo> = new Vector.<HomelandAuthorityInfo>();
      
      AUTHORITY_CONFIG.push(new HomelandAuthorityInfo(1,1,0,1,1,1,1,1,1,1));
      AUTHORITY_CONFIG.push(new HomelandAuthorityInfo(0,0,1,0,1,1,1,1,1,1));
      AUTHORITY_CONFIG.push(new HomelandAuthorityInfo(0,0,1,0,0,1,1,0,0,0));
      AUTHORITY_CONFIG.push(new HomelandAuthorityInfo(0,0,1,0,0,0,0,0,0,0));
      
      private var _isCanDisband:Boolean;
      
      private var _isCanTransferPatriarch:Boolean;
      
      private var _isCanExit:Boolean;
      
      private var _isCanAppointVicePatriarch:Boolean;
      
      private var _isCanAppointHonorResident:Boolean;
      
      private var _isCanInvite:Boolean;
      
      private var _isCanApprove:Boolean;
      
      private var _isCanModifyLayout:Boolean;
      
      private var _isCanModifyFacility:Boolean;
      
      private var _isCanExpand:Boolean;
      
      public function HomelandAuthorityInfo(param1:int, param2:int, param3:int, param4:int, param5:int, param6:int, param7:int, param8:int, param9:int, param10:int)
      {
         super();
         this._isCanDisband = param1 == 1;
         this._isCanTransferPatriarch = param2 == 1;
         this._isCanExit = param3 == 1;
         this._isCanAppointVicePatriarch = param4 == 1;
         this._isCanAppointHonorResident = param5 == 1;
         this._isCanInvite = param6 == 1;
         this._isCanApprove = param7 == 1;
         this._isCanModifyLayout = param8 == 1;
         this._isCanModifyFacility = param9 == 1;
         this._isCanExpand = param10 == 1;
      }
      
      public static function getAuthorityInfoByMemberType(param1:int) : HomelandAuthorityInfo
      {
         if(param1 > AUTHORITY_CONFIG.length || param1 <= 0)
         {
            throw new Error("HomelandAtuhorityInfo memberType error");
         }
         return AUTHORITY_CONFIG[param1 - 1];
      }
      
      public function get isCanDisband() : Boolean
      {
         return this._isCanDisband;
      }
      
      public function get isCanTransferPatriarch() : Boolean
      {
         return this._isCanTransferPatriarch;
      }
      
      public function get isCanExit() : Boolean
      {
         return this._isCanExit;
      }
      
      public function get isCanAppointVicePatriarch() : Boolean
      {
         return this._isCanAppointVicePatriarch;
      }
      
      public function get isCanAppointHonorResident() : Boolean
      {
         return this._isCanAppointHonorResident;
      }
      
      public function get isCanInvite() : Boolean
      {
         return this._isCanInvite;
      }
      
      public function get isCanApprove() : Boolean
      {
         return this._isCanApprove;
      }
      
      public function get isCanModifyLayout() : Boolean
      {
         return this._isCanModifyLayout;
      }
      
      public function get isCanModifyFacility() : Boolean
      {
         return this._isCanModifyFacility;
      }
      
      public function get isCanExpand() : Boolean
      {
         return this._isCanExpand;
      }
   }
}

