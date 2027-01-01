@EndUserText.label: 'Neptune Quiz App (CDS): Current User'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.ignorePropagatedAnnotations: true

define view entity ZNEPT_QZ_I_CURRENT_USER
  as select from t000
{
      @EndUserText.label: 'User ID'
      @EndUserText.quickInfo: 'Backend User ID of the current user'
  key cast( $session.user as xubname ) as UserId,

      @EndUserText.label: 'Language'
      @EndUserText.quickInfo: 'Login Language'
      $session.system_language         as Language
}
where
  t000.mandt = $session.client
