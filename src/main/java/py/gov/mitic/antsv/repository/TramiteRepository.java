package py.gov.mitic.htv.repository;

import jakarta.persistence.LockModeType;
import java.util.Optional;
import java.util.List;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.*;
import org.springframework.data.repository.query.Param;
import py.gov.mitic.htv.model.Tramite;

public interface TramiteRepository extends JpaRepository<Tramite, Long>, JpaSpecificationExecutor<Tramite> {
    @Query("select t from Tramite t, Formulario f where t.idFormulario = f.id " +
        "and f.idTipoTramite = :tipo and t.idSolicitante = :usuario and t.estado <> 'FINALIZADO' and t.modalidadAtencion = 'ONLINE' " +
        "order by t.actualizadoEn desc, t.id desc")
    List<Tramite> enCurso(@Param("tipo") Long tipo, @Param("usuario") Long usuario, Pageable pagina);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select t from Tramite t where t.id = :id")
    Optional<Tramite> bloquear(@Param("id") Long id);
}
