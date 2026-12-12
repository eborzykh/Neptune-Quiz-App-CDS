CLASS lhc_Question DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR Question RESULT result.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR Question RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR Question RESULT result.

    METHODS activitySetCorrect FOR MODIFY
      IMPORTING keys FOR ACTION Question~activitySetCorrect.

    METHODS activitySetIncorrect FOR MODIFY
      IMPORTING keys FOR ACTION Question~activitySetIncorrect.

ENDCLASS.

CLASS lhc_Question IMPLEMENTATION.

  METHOD get_instance_features.
  ENDMETHOD.

  METHOD get_instance_authorizations.

    IF requested_authorizations-%action-activitySetCorrect = if_abap_behv=>mk-on
    OR requested_authorizations-%action-activitySetIncorrect = if_abap_behv=>mk-on.

      READ ENTITIES OF znept_qz_i_quiz_m IN LOCAL MODE
        ENTITY quiz
          FIELDS ( uploadby )
          WITH CORRESPONDING #( keys )
        RESULT DATA(lt_quiz).

      LOOP AT keys ASSIGNING FIELD-SYMBOL(<fs_key>).

        READ TABLE lt_quiz WITH KEY TestId = <fs_key>-TestId ASSIGNING FIELD-SYMBOL(<fs_quiz>).
        IF sy-subrc = 0.
          DATA(lv_auth_change) = COND #( WHEN <fs_quiz>-uploadby = sy-uname THEN if_abap_behv=>auth-allowed
                    																		ELSE if_abap_behv=>auth-unauthorized ).

          APPEND INITIAL LINE TO result ASSIGNING FIELD-SYMBOL(<fs_result>).
          <fs_result>-%key = <fs_key>-%key.

          <fs_result>-%action-activitySetCorrect = lv_auth_change.
          <fs_result>-%action-activitySetIncorrect = lv_auth_change.
        ENDIF.
      ENDLOOP.
    ENDIF.

  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD activitySetCorrect.

    DATA: lv_test_id      TYPE znept_qz_test_id_de,
          lt_api_progress TYPE znept_qz_api_progress_t.

    LOOP AT keys ASSIGNING FIELD-SYMBOL(<fs_key>).
      lv_test_id = <fs_key>-TestId.

      APPEND INITIAL LINE TO lt_api_progress ASSIGNING FIELD-SYMBOL(<fs_api_progress>).
      <fs_api_progress>-question_id = <fs_key>-QuestionId.
      <fs_api_progress>-correct = abap_true.
      <fs_api_progress>-active_on = sy-datum.
      <fs_api_progress>-active_at = sy-uzeit.
    ENDLOOP.

    IF NOT lt_api_progress IS INITIAL AND lv_test_id IS NOT INITIAL.
      CALL FUNCTION 'ZNEPT_QZ_API_SET_PROGRESS'
        EXPORTING
          iv_test_id      = lv_test_id
          it_api_progress = lt_api_progress.
    ENDIF.

  ENDMETHOD.

  METHOD activitySetIncorrect.

    DATA: lv_test_id      TYPE znept_qz_test_id_de,
          lt_api_progress TYPE znept_qz_api_progress_t.

    LOOP AT keys ASSIGNING FIELD-SYMBOL(<fs_key>).
      lv_test_id = <fs_key>-TestId.
      	
      APPEND INITIAL LINE TO lt_api_progress ASSIGNING FIELD-SYMBOL(<fs_api_progress>).
      <fs_api_progress>-question_id = <fs_key>-QuestionId.
      <fs_api_progress>-correct = abap_false.
      <fs_api_progress>-active_on = sy-datum.
      <fs_api_progress>-active_at = sy-uzeit.
    ENDLOOP.

    IF NOT lt_api_progress IS INITIAL AND lv_test_id IS NOT INITIAL.
      CALL FUNCTION 'ZNEPT_QZ_API_SET_PROGRESS'
        EXPORTING
          iv_test_id      = lv_test_id
          it_api_progress = lt_api_progress.
    ENDIF.

  ENDMETHOD.

ENDCLASS.
